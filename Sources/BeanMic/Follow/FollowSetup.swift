// SPDX-License-Identifier: Apache-2.0

import AppKit

// A menu-bar app has no Edit menu to handle Command-V.
private final class PairingField: NSSecureTextField {
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command,
           let editor = currentEditor() {
            switch event.charactersIgnoringModifiers {
            case "v": editor.paste(nil); return true
            case "a": editor.selectAll(nil); return true
            default: break
            }
        }
        return super.performKeyEquivalent(with: event)
    }
}

@MainActor
enum FollowSetup {
    static func configure(_ role: FollowRole) -> FollowConfig? {
        let alert = NSAlert()
        switch role {
        case .standalone:
            alert.messageText = "关闭自动跟随并删除本机配对码？"
            alert.informativeText = "BeanMic 将恢复原来的快捷键设置并直接连接录音豆。"
            alert.addButton(withTitle: "关闭并忘记配对")
        case .host:
            alert.messageText = "将这台 Mac 设为主机？"
            alert.informativeText = "主机通过蓝牙连接录音豆。每次开始录音时，最近操作的 Mac 会收到音频并触发微信输入法（左 ⌥ + 左 ⌘）。配对码会重新生成，旧配对将失效。"
            alert.addButton(withTitle: "生成配对码")
        case .receiver:
            alert.messageText = "输入主机上的配对码"
            alert.informativeText = "请只与自己的主机配对。此 Mac 会发送键鼠空闲时长，接收音频并调用微信输入法（左 ⌥ + 左 ⌘）。两台 Mac 都需要 BlackHole 2ch。"
            let field = PairingField(frame: NSRect(x: 0, y: 0, width: 380, height: 26))
            field.placeholderString = "粘贴 32 位配对码，可包含连字符"
            alert.accessoryView = field
            alert.window.initialFirstResponder = field
            alert.addButton(withTitle: "连接")
            alert.addButton(withTitle: "取消")
            while alert.runModal() == .alertFirstButtonReturn {
                if let key = PairingKey(code: field.stringValue) { return FollowConfig(role: role, key: key) }
                alert.messageText = "配对码格式不正确，请重新输入"
            }
            return nil
        }
        alert.addButton(withTitle: "取消")
        guard alert.runModal() == .alertFirstButtonReturn else { return nil }
        if role == .standalone { return .off }
        let key = PairingKey()
        show(key)
        return FollowConfig(role: role, key: key)
    }

    static func show(_ key: PairingKey) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "在另一台 Mac 上选择「接收端」"
        alert.informativeText = "输入下方配对码即可在同一局域网自动连接。请妥善保管，复制后记得清除剪贴板。"
        let field = NSTextField(labelWithString: key.code)
        field.font = .monospacedSystemFont(ofSize: 15, weight: .medium)
        field.isSelectable = true
        field.sizeToFit()
        alert.accessoryView = field
        alert.addButton(withTitle: "完成")
        alert.addButton(withTitle: "复制配对码")
        if alert.runModal() == .alertSecondButtonReturn {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(key.code, forType: .string)
        }
    }
}
