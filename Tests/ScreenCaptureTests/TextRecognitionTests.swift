import CoreGraphics
import CoreText
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import ScreenCapture

struct TextRecognitionTests {
    @Test(arguments: [
        [OCRLanguage.portuguese], [.spanish], [.english],
        [.portuguese, .spanish], [.portuguese, .english], [.spanish, .english], OCRLanguage.allCases
    ])
    func recognizesSelectedLanguages(languages: [OCRLanguage]) async throws {
        try await withTextImage("Texto local 123") { source in
            let text = try await TextRecognition.recognize(in: source, languages: languages)
            #expect(text.contains("Texto local 123"))
        }
    }

    @Test
    func preservesAccents() async throws {
        let expected = "A\u{00E7}\u{00E3}o e informa\u{00E7}\u{00E3}o"
        try await withTextImage(expected) { source in
            let text = try await TextRecognition.recognize(in: source, languages: [.portuguese])
            #expect(text == expected)
        }
    }

    @Test
    func rejectsEmptyLanguageSelection() async throws {
        try await withTextImage("Texto local 123") { source in
            await #expect(throws: TextRecognition.RecognitionError.self) {
                try await TextRecognition.recognize(in: source, languages: [])
            }
        }
    }

    @Test
    func cancelledRecognitionThrowsCancellation() async throws {
        try await withTextImage("Texto local 123") { source in
            let task = Task { try await TextRecognition.recognize(in: source) }
            task.cancel()
            await #expect(throws: CancellationError.self) {
                try await task.value
            }
        }
    }

    @Test
    func emptyImageHasNoText() async throws {
        try await withTextImage("") { source in
            let text = try await TextRecognition.recognize(in: source)
            #expect(text.isEmpty)
        }
    }

    @Test
    func rejectsInvalidImage() async throws {
        try await withTextImage("") { source in
            try Data("arquivo invalido".utf8).write(to: source)
            await #expect(throws: (any Error).self) {
                try await TextRecognition.recognize(in: source)
            }
        }
    }

    @Test
    func rejectsMissingImage() async {
        let source = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("ausente.png")
        await #expect(throws: (any Error).self) {
            try await TextRecognition.recognize(in: source)
        }
    }
}

private func withTextImage(
    _ text: String,
    body: (URL) async throws -> Void
) async throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    defer {
        do {
            try FileManager.default.removeItem(at: directory)
        } catch {
            Issue.record("Falha ao limpar imagens de teste: \(error)")
        }
    }
    let source = directory.appendingPathComponent("texto.png")
    let context = try #require(CGContext(
        data: nil, width: 960, height: 180, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ))
    context.setFillColor(CGColor(gray: 1, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: 960, height: 180))
    let font = CTFontCreateWithName("Helvetica" as CFString, 64, nil)
    let attributed = NSAttributedString(string: text, attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): font,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 0, alpha: 1)
    ])
    context.textPosition = CGPoint(x: 30, y: 60)
    CTLineDraw(CTLineCreateWithAttributedString(attributed), context)
    let image = try #require(context.makeImage())
    let destination = try #require(CGImageDestinationCreateWithURL(
        source as CFURL, UTType.png.identifier as CFString, 1, nil
    ))
    CGImageDestinationAddImage(destination, image, nil)
    try #require(CGImageDestinationFinalize(destination))
    try await body(source)
}
