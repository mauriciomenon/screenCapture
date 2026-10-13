import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import ScreenCapture

struct ImageOutputTests {
    @Test(arguments: CaptureFormat.allCases)
    func savesRequestedFormatAndDimensions(format: CaptureFormat) async throws {
        try await withOutputImage { source, directory in
            let output = try await ImageOutput.save(source: source, directory: directory, format: format)
            #expect(output != source)
            #expect(output.deletingLastPathComponent().path == directory.path)
            #expect(output.pathExtension == format.rawValue)
            let imageSource = try #require(CGImageSourceCreateWithURL(output as CFURL, nil))
            let expected = format == .png ? UTType.png : UTType.jpeg
            #expect(CGImageSourceGetType(imageSource) as String? == expected.identifier)
            let image = try #require(CGImageSourceCreateImageAtIndex(imageSource, 0, nil))
            #expect(image.width == 120)
            #expect(image.height == 80)
            if format == .png {
                #expect(try Data(contentsOf: output) == Data(contentsOf: source))
            }
        }
    }

    @Test
    func jpegFlattensTransparencyOnWhite() async throws {
        try await withOutputImage { source, directory in
            let output = try await ImageOutput.save(source: source, directory: directory, format: .jpg)
            let imageSource = try #require(CGImageSourceCreateWithURL(output as CFURL, nil))
            let image = try #require(CGImageSourceCreateImageAtIndex(imageSource, 0, nil))
            let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
            let context = try #require(CGContext(
                data: nil, width: 120, height: 80, bitsPerComponent: 8, bytesPerRow: 120 * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
            ))
            context.draw(image, in: CGRect(x: 0, y: 0, width: 120, height: 80))
            let bytes = try #require(context.data).assumingMemoryBound(to: UInt8.self)
            #expect(bytes[0] > 245 && bytes[1] > 245 && bytes[2] > 245)
            let center = (40 * 120 + 60) * 4
            #expect(bytes[center] > 230)
            #expect(bytes[center + 1] < 25)
            #expect(bytes[center + 2] < 25)
        }
    }

    @Test(arguments: CaptureFormat.allCases)
    func rejectsMissingDirectory(format: CaptureFormat) async throws {
        try await withOutputImage { source, directory in
            let missing = directory.appendingPathComponent("ausente")
            await #expect(throws: (any Error).self) {
                try await ImageOutput.save(source: source, directory: missing, format: format)
            }
            #expect(!FileManager.default.fileExists(atPath: missing.path))
        }
    }

    @Test(arguments: CaptureFormat.allCases)
    func rejectsInvalidImage(format: CaptureFormat) async throws {
        try await withOutputImage { source, directory in
            try Data("arquivo invalido".utf8).write(to: source)
            await #expect(throws: (any Error).self) {
                try await ImageOutput.save(source: source, directory: directory, format: format)
            }
        }
    }

    @Test
    func concurrentSavesKeepBothImages() async throws {
        try await withOutputImage { source, directory in
            async let firstSave = ImageOutput.save(source: source, directory: directory, format: .png)
            async let secondSave = ImageOutput.save(source: source, directory: directory, format: .png)
            let (first, second) = try await (firstSave, secondSave)
            #expect(first != second)
            #expect(try Data(contentsOf: first) == Data(contentsOf: source))
            #expect(try Data(contentsOf: second) == Data(contentsOf: source))
            #expect(try FileManager.default.contentsOfDirectory(atPath: directory.path).count == 2)
        }
    }
}

private func withOutputImage(body: (URL, URL) async throws -> Void) async throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    defer {
        do {
            try FileManager.default.removeItem(at: directory)
        } catch {
            Issue.record("Falha ao limpar imagens de teste: \(error)")
        }
    }
    let source = directory.appendingPathComponent("origem.png")
    let outputDirectory = directory.appendingPathComponent("saida")
    try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: false)
    let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
    let context = try #require(CGContext(
        data: nil, width: 120, height: 80, bitsPerComponent: 8, bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
    ))
    context.setFillColor(try #require(CGColor(colorSpace: colorSpace, components: [1, 0, 0, 1])))
    context.fill(CGRect(x: 40, y: 20, width: 40, height: 40))
    let image = try #require(context.makeImage())
    let destination = try #require(CGImageDestinationCreateWithURL(
        source as CFURL, UTType.png.identifier as CFString, 1, nil
    ))
    CGImageDestinationAddImage(destination, image, nil)
    try #require(CGImageDestinationFinalize(destination))
    try await body(source, outputDirectory)
}
