// SPDX-License-Identifier: Apache-2.0
import AppKit

/// A template mask lets AppKit choose the foreground for the current menu bar.
enum RecorderIcon: CaseIterable {
    case ready, active, interrupted, disconnected

    var tint: NSColor? {
        switch self {
        case .ready, .disconnected: return nil
        case .active: return .systemRed
        case .interrupted: return .systemOrange
        }
    }

    func image(language: InterfaceLanguage) -> NSImage {
        let label: String
        switch self {
        case .ready: label = language.text("就绪", "Ready")
        case .active: label = language.text("收音中", "Audio active")
        case .interrupted: label = language.text("音频中断", "Audio interrupted")
        case .disconnected: label = language.text("未连接", "Disconnected")
        }
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            self.draw(in: ctx)
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "BeanMic · " + label
        return image
    }

    private func draw(in ctx: CGContext) {
        ctx.saveGState()
        defer { ctx.restoreGState() }
        // Isolate the cutouts from whatever is behind the status item.
        ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        defer { ctx.endTransparencyLayer() }
        ctx.setStrokeColor(gray: 0, alpha: 1)
        ctx.setFillColor(gray: 0, alpha: 1)
        ctx.setLineCap(.round)
        func line(_ a: CGPoint, _ b: CGPoint, width: CGFloat) {
            ctx.setLineWidth(width)
            ctx.move(to: a)
            ctx.addLine(to: b)
            ctx.strokePath()
        }

        let face = CGRect(x: 1.25, y: 1.5, width: 15, height: 15)
        let filled = self == .active || self == .interrupted
        ctx.setLineWidth(1.5)
        ctx.strokeEllipse(in: face)
        if filled { ctx.fillEllipse(in: face) }
        // The recorder's raised side button.
        line(CGPoint(x: 16.8, y: 10.6), CGPoint(x: 16.1, y: 12.4), width: 1.8)

        if self == .disconnected {
            let start = CGPoint(x: 1.7, y: 16.3), end = CGPoint(x: 16.3, y: 1.7)
            ctx.setBlendMode(.clear)
            line(start, end, width: 4)
            ctx.setBlendMode(.normal)
            line(start, end, width: 1.7)
            return
        }
        ctx.translateBy(x: face.midX, y: face.midY)
        if filled { ctx.setBlendMode(.clear) }
        if self == .interrupted {
            line(CGPoint(x: 0, y: -0.6), CGPoint(x: 0, y: 4), width: 2.2)
            ctx.fillEllipse(in: CGRect(x: -1.2, y: -4.8, width: 2.4, height: 2.4))
        } else {
            ctx.rotate(by: -.pi / 14)
            for (i, height) in [1.6, 4.8, 8.0, 4.8, 1.6].enumerated() {
                let x = CGFloat(i - 2) * 2.45
                line(CGPoint(x: x, y: -height / 2), CGPoint(x: x, y: height / 2), width: 1.5)
            }
        }
    }
}
