// SPDX-License-Identifier: Apache-2.0
import AppKit
import Testing
@testable import BeanMic

@MainActor
@Test func menuBarMasksAreDistinctAtBothDisplayScales() throws {
    for scale in [1, 2] {
        var masks = Set<Data>()
        for state in RecorderIcon.allCases {
            let image = state.image(language: .english)
            #expect(image.isTemplate)
            #expect(image.size == NSSize(width: 18, height: 18))
            #expect(image.accessibilityDescription != state.image(language: .chinese).accessibilityDescription)
            let size = 18 * scale
            let bitmap = try #require(NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size,
                pixelsHigh: size, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                colorSpaceName: .deviceRGB, bytesPerRow: size * 4, bitsPerPixel: 32))
            let context = try #require(NSGraphicsContext(bitmapImageRep: bitmap))
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = context
            image.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
            NSGraphicsContext.restoreGraphicsState()
            let pixels = try #require(bitmap.bitmapData)
            let mask = Data((0..<(size * size)).map { pixels[$0 * 4 + 3] })
            #expect(mask.contains(255))
            #expect(mask.first == 0)
            masks.insert(mask)
        }
        #expect(masks.count == RecorderIcon.allCases.count)
    }
}

@MainActor
@Test func batteryBadgePreservesAudioStatusAndIdentifiesTheLowComponent() {
    let reading = BatteryReading(recorder: 10, chargingCase: 15, recorderCharging: true)
    for icon in [RecorderIcon.ready, .active, .interrupted] {
        let image = icon.image(language: .english, warning: reading.low)
        let description = image.accessibilityDescription ?? ""
        #expect(image.isTemplate)
        #expect(image.size == NSSize(width: 28, height: 18))
        #expect(description.hasPrefix(icon.image(language: .english).accessibilityDescription ?? ""))
        #expect(description.contains("15%"))
        #expect(!description.contains("10%"))
        let charging = BatteryReading(recorder: 10, chargingCase: 20, recorderCharging: true)
        #expect(icon.image(language: .english, warning: charging.low).size.width == 18)
    }
}
