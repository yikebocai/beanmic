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
