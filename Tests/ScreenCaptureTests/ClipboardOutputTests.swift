import AppKit
import Testing
@testable import ScreenCapture

@MainActor
struct ClipboardOutputTests {
    @Test func copiesPNGImage() throws {
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let bitmap = try #require(NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 2,
            pixelsHigh: 2, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
            isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0))
        let data = try #require(bitmap.representation(using: .png, properties: [:]))
        try ClipboardOutput.copyImage(data, to: pasteboard)
        #expect(pasteboard.data(forType: .png) == data)
    }

    @Test func copiesOnlyText() throws {
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        #expect(try ClipboardOutput.copyText("Texto reconhecido 123", to: pasteboard))
        #expect(pasteboard.string(forType: .string) == "Texto reconhecido 123")
        #expect(pasteboard.data(forType: .png) == nil)
    }

    @Test func emptyTextPreservesClipboard() throws {
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        #expect(pasteboard.setString("Manter conteudo", forType: .string))
        let changeCount = pasteboard.changeCount
        #expect(try !ClipboardOutput.copyText(" \n\t", to: pasteboard))
        #expect(pasteboard.changeCount == changeCount)
        #expect(pasteboard.string(forType: .string) == "Manter conteudo")
    }

    @Test func invalidImagePreservesClipboard() throws {
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        #expect(pasteboard.setString("Manter conteudo", forType: .string))
        let changeCount = pasteboard.changeCount
        #expect(throws: (any Error).self) {
            try ClipboardOutput.copyImage(Data("invalido".utf8), to: pasteboard)
        }
        #expect(pasteboard.changeCount == changeCount)
    }
}
