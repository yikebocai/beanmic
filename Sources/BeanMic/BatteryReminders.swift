// SPDX-License-Identifier: Apache-2.0
import AppKit
import UserNotifications

struct BatteryReading: Equatable {
    static let threshold = 20
    var recorder: Int?
    var chargingCase: Int?
    var recorderCharging = false
    var caseCharging = false

    /// The two levels and their charging flags can arrive in different BLE frames.
    /// Use cached levels for display, but alert only on a new sample or unplug.
    mutating func update(recorder: Int? = nil, chargingCase: Int? = nil,
                         recorderCharging: Bool? = nil, caseCharging: Bool? = nil) -> BatteryWarning {
        let checkRecorder = recorder != nil || (self.recorderCharging && recorderCharging == false)
        let checkCase = chargingCase != nil || (self.caseCharging && caseCharging == false)
        if let recorder { self.recorder = recorder }
        if let chargingCase { self.chargingCase = chargingCase }
        if let recorderCharging { self.recorderCharging = recorderCharging }
        if let caseCharging { self.caseCharging = caseCharging }
        return BatteryWarning(recorder: checkRecorder ? low.recorder : nil,
                              chargingCase: checkCase ? low.chargingCase : nil)
    }

    var low: BatteryWarning {
        func warning(_ percent: Int?, _ charging: Bool) -> Int? {
            guard !charging, let percent, (0..<Self.threshold).contains(percent) else { return nil }
            return percent
        }
        return BatteryWarning(recorder: warning(recorder, recorderCharging),
                              chargingCase: warning(chargingCase, caseCharging))
    }
}

struct BatteryWarning: Equatable {
    var recorder: Int?
    var chargingCase: Int?

    var minimum: Int? { [recorder, chargingCase].compactMap { $0 }.min() }

    func stillLow(in reading: BatteryReading) -> Self {
        let current = reading.low
        return Self(recorder: recorder == current.recorder ? recorder : nil,
                    chargingCase: chargingCase == current.chargingCase ? chargingCase : nil)
    }

    func message(_ language: InterfaceLanguage) -> String {
        var lines: [String] = []
        if let recorder {
            lines.append(language.text("录音豆剩余 \(recorder)%，请放回充电盒。", "Recorder at \(recorder)%. Place it in the charging case."))
        }
        if let chargingCase {
            lines.append(language.text("充电盒剩余 \(chargingCase)%，请接上电源。", "Charging case at \(chargingCase)%. Connect it to power."))
        }
        return lines.joined(separator: "\n")
    }
}

@MainActor
final class BatteryReminders: NSObject, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list])
    }

    func prepare() {
        Task {
            let allowed = await authorize()
            Log.write(allowed ? "低电量系统通知已授权" : "低电量系统通知未授权，保留菜单栏提示")
        }
    }

    func notify(_ warning: BatteryWarning, current: @escaping () -> BatteryReading?) {
        Task {
            // Let an adjacent charging frame supersede a low reading when docking.
            try? await Task.sleep(for: .milliseconds(300))
            guard await authorize(), let reading = current() else { return }
            let active = warning.stillLow(in: reading)
            guard active.minimum != nil else { return }
            let language = InterfaceLanguage.selected()
            let title = language.text("电量不足，请充电", "Low battery")
            _ = await send(title: title, body: active.message(language))
        }
    }

    private func authorize() async -> Bool {
        do {
            let settings = await center.notificationSettings()
            switch settings.authorizationStatus {
            case .notDetermined: return try await center.requestAuthorization(options: [.alert])
            case .authorized, .provisional: return true
            default: return false
            }
        } catch {
            Log.write("无法获取低电量通知授权：\(error.localizedDescription)")
            return false
        }
    }

    private func send(title: String, body: String) async -> Bool {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        do {
            try await center.add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
            Log.write("已提交通知 · \(title)")
            return true
        } catch {
            Log.write("系统通知发送失败：\(error.localizedDescription)")
            return false
        }
    }

    func test(language: InterfaceLanguage) {
        Task {
            let title = language.text("低电量提醒测试", "Low Battery Alert Test")
            let body = language.text("录音豆或充电盒电量低于 20% 且未充电时，会在这里提醒你。", "Alerts appear here when the recorder or charging case is below 20% and not charging.")
            guard await authorize(), await send(title: title, body: body) else {
                let alert = NSAlert()
                alert.messageText = language.text("无法显示通知", "Notifications unavailable")
                alert.informativeText = language.text("请在「系统设置 → 通知 → BeanMic」允许通知。低电量时菜单栏仍会显示提示。", "Allow notifications in System Settings → Notifications → BeanMic. The menu bar still shows low battery warnings.")
                alert.runModal()
                return
            }
        }
    }
}
