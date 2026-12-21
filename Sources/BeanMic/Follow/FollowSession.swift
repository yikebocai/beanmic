// SPDX-License-Identifier: Apache-2.0

import AppKit
import AVFoundation
import OpenBeanKit

protocol FollowAudioOutput: AnyObject {
    var isRunning: Bool { get }
    func ensureRunning() throws
    func ensureDeviceUnmutedAndFullVolume()
    func clearBuffer()
    func feed(_ pcm: AVAudioPCMBuffer, gain: Float) -> Float
}

extension AudioBridge: FollowAudioOutput {}

/// Owns a single paired connection. Only a receiver decodes incoming frames.
/// The peer can request one fixed WeType shortcut, never arbitrary key events.
@MainActor
final class FollowSession {
    let config: FollowConfig
    private let audio: FollowAudioOutput
    private let readIdle: () -> UInt32
    private let canTrigger: () -> Bool
    private var lastStatus = ""
    private let network: FollowLink
    private var router = FollowRouter()
    private var decoder: OpusDecoder?
    private var weType: WeTypeShortcut
    private var generation = 0
    private var finishing = false
    private var tick: DispatchSourceTimer?
    private var observers: [NSObjectProtocol] = []
    var onChange: (() -> Void)?
    var onLocalInterrupt: (() -> Void)?
    var onBluetoothChange: ((Bool) -> Void)?
    var bluetoothBusy: () -> Bool = { false }
    private var handoff = SmartStandalone()
    private var sleeping = false
    private var releasedForSleep = false
    var direct: Bool { handoff.direct }
    private var smart: Bool { config.role == .receiver && config.smartStandalone }

    var target: FollowRouter.Target { router.target }
    var receiving: Bool { decoder != nil || finishing }
    var connected: Bool { network.ready }
    var directStatus: String {
        guard connected else { return "智能独立 · 蓝牙直连" }
        return bluetoothBusy() ? "主机已恢复 · 本次结束后交还" : "主机已恢复 · 准备交还"
    }

    var status: String {
        if receiving { return "正在接收 · BlackHole 2ch" }
        switch target {
        case .remote: return "正在转发到接收端"
        case .interrupted: return "本次输入已中断，请结束后重试"
        case .local: return "正在本机收音"
        case .idle: break
        }
        if direct { return directStatus }
        guard connected else {
            if smart { return "智能独立 · 等待主机或转为直连" }
            return network.status
        }
        if config.role == .receiver {
            if !audio.isRunning { return "已连接 · 等待 BlackHole 2ch" }
            if !canTrigger() { return "已连接 · 请检查微信输入法和辅助功能" }
            return "已连接主机 · 等待输入"
        }
        switch router.preferred(local: readIdle(), now: now) {
        case .remote: return "下次输入 · 接收端"
        case .local: return "下次输入 · 本机"
        default: return "等待电脑解锁"
        }
    }

    private var now: TimeInterval { ProcessInfo.processInfo.systemUptime }
    private var activity: UInt32 {
        !direct && !sleeping && audio.isRunning && canTrigger() ? readIdle() : .max
    }

    init?(config: FollowConfig, audio: FollowAudioOutput,
          readIdle: @escaping () -> UInt32 = { MacActivity.idle },
          canTrigger: @escaping () -> Bool = {
              HotkeyManager.isAccessibilityTrusted &&
                  !NSRunningApplication.runningApplications(withBundleIdentifier: "com.tencent.inputmethod.wetype").isEmpty
          }, weType: WeTypeShortcut = WeTypeShortcut()) {
        guard let key = config.key, config.role != .standalone else { return nil }
        self.readIdle = readIdle
        self.canTrigger = canTrigger
        self.weType = weType
        self.audio = audio
        self.config = config
        network = FollowLink(role: config.role, key: key)
    }

    func start() {
        network.activity = { [weak self] in self?.activity ?? .max }
        network.onPacket = { [weak self] packet in self?.process(packet) }
        network.onChange = { [weak self] in
            guard let self else { return }
            self.handoff.observe(connected: self.connected, now: self.now)
            self.onChange?()
        }
        network.onDisconnect = { [weak self] in
            guard let self else { return }
            self.handoff.observe(connected: false, now: self.now)
            self.router.disconnected()
            self.finishReceiving()
            self.onChange?()
        }
        handoff.observe(connected: false, now: now)
        network.start()
        let timer = DispatchSource.makeTimerSource(queue: .main)
        timer.schedule(deadline: .now() + 1, repeating: 1)
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            if self.config.role == .receiver {
                if !self.audio.isRunning { try? self.audio.ensureRunning() }
                if self.receiving { self.audio.ensureDeviceUnmutedAndFullVolume() }
            }
            if self.readIdle() == .max { self.interruptLocal() }
            self.checkHandoff()
            self.refreshStatus()
        }
        tick = timer
        timer.resume()
        let center = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.willSleepNotification, NSWorkspace.didWakeNotification,
                     NSWorkspace.sessionDidResignActiveNotification] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    if name == NSWorkspace.didWakeNotification { self?.wake() }
                    else if name == NSWorkspace.willSleepNotification { self?.sleep() }
                    else { self?.interruptLocal() }
                }
            })
        }
    }

    private func checkHandoff() {
        guard smart, !sleeping else { return }
        let busy = receiving || bluetoothBusy() || target == .local
        guard let enable = handoff.update(connected: connected, unlocked: readIdle() != .max,
                                          busy: busy, now: now) else { return }
        // Request BLE cancellation before the next activity report can
        // make this receiver a network target again.
        if !enable { router.end() }
        onBluetoothChange?(enable)
        onChange?()
    }

    func sleep() {
        guard !sleeping else { return }
        sleeping = true
        interruptLocal()
        network.stop()
        // Release an idle recorder before sleep, even if macOS keeps BLE alive.
        guard (config.role == .host || direct), !bluetoothBusy() else { return }
        releasedForSleep = config.role == .host
        if direct {
            handoff = SmartStandalone()
            router.end()
        }
        onBluetoothChange?(false)
    }

    func wake() {
        guard sleeping else { return }
        sleeping = false
        if !direct { handoff = SmartStandalone() }
        handoff.observe(connected: false, now: now)
        network.start()
        if releasedForSleep {
            releasedForSleep = false
            onBluetoothChange?(true)
        }
    }

    func stop() {
        observers.forEach { NSWorkspace.shared.notificationCenter.removeObserver($0) }
        observers = []
        tick?.cancel()
        tick = nil
        network.stop()
        finishReceiving()
    }

    func begin() {
        guard target == .idle else { return }
        router.begin(local: readIdle(), now: now)
        if target == .remote { network.send(.start) }
        onChange?()
    }

    func forward(_ frame: [UInt8]) {
        guard target == .remote, frame.count <= 1275, !frame.isEmpty else { return }
        network.send(.opus(Data(frame)))
    }

    func end() {
        if target == .remote { network.send(.stop) }
        router.end()
        onChange?()
    }

    func interruptStream() {
        if target == .remote { network.send(.stop) }
        router.interrupt()
        onChange?()
    }

    private func interruptLocal() {
        if receiving {
            network.send(.activity(.max))
            finishReceiving()
        }
        if target == .local {
            router.interrupt()
            onLocalInterrupt?()
            onChange?()
        }
    }

    private func process(_ packet: FollowPacket) {
        switch packet {
        case .activity(let idle):
            router.report(idle, now: now)
            if idle == .max && target == .remote { interruptStream() }
            refreshStatus()
        case .start:
            guard activity != .max, decoder == nil, let newDecoder = try? OpusDecoder() else {
                network.send(.activity(.max))
                return
            }
            if finishing { finishReceiving() }
            generation += 1
            decoder = newDecoder
            audio.clearBuffer()
            weType.start()
            onChange?()
        case .opus(let data):
            guard let decoder, let pcm = try? decoder.decode(Array(data)) else { return }
            _ = audio.feed(pcm, gain: 2.0)
        case .stop:
            guard decoder != nil else { return }
            decoder = nil
            finishing = true
            let token = generation
            Task { @MainActor [weak self] in
                try? await Task.sleep(for: .milliseconds(180))
                guard let self, self.generation == token else { return }
                self.finishReceiving()
            }
        case .heartbeat: break
        }
    }

    private func refreshStatus() {
        let value = status
        guard value != lastStatus else { return }
        lastStatus = value
        onChange?()
    }

    private func finishReceiving() {
        guard receiving else { return }
        generation += 1
        decoder = nil
        finishing = false
        audio.clearBuffer()
        weType.finish()
        onChange?()
    }
}
