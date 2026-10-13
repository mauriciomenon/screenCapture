import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

nonisolated enum ImageOutput {
    @concurrent
    static func save(source: URL, directory: URL, format: CaptureFormat) async throws -> URL {
        try Task.checkCancellation()
        guard let input = CGImageSourceCreateWithURL(source as CFURL, nil),
              CGImageSourceGetType(input) as String? == UTType.png.identifier,
              CGImageSourceGetStatus(input) == .statusComplete else {
            throw OutputError.invalidImage
        }

        let timestamp = DateFormatter()
        timestamp.locale = Locale(identifier: "en_US_POSIX")
        timestamp.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let name = "Captura-\(timestamp.string(from: .now))-\(UUID().uuidString.prefix(8)).\(format.rawValue)"
        let output = directory.appendingPathComponent(name)
        let imageData = format == .jpg ? try jpegData(from: input) : nil
        try Task.checkCancellation()
        do {
            if let imageData {
                try imageData.write(to: output, options: .withoutOverwriting)
            } else {
                try FileManager.default.copyItem(at: source, to: output)
            }
        } catch {
            throw OutputError.writeFailed(error.localizedDescription)
        }
        return output
    }

    private static func jpegData(from input: CGImageSource) throws -> Data {
        guard let image = CGImageSourceCreateImageAtIndex(input, 0, nil) else {
            throw OutputError.invalidImage
        }
        let colorSpace: CGColorSpace
        if let original = image.colorSpace, original.model == .rgb {
            colorSpace = original
        } else {
            colorSpace = CGColorSpaceCreateDeviceRGB()
        }
        guard let context = CGContext(
            data: nil, width: image.width, height: image.height,
            bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ) else {
            throw OutputError.encodingFailed
        }
        let bounds = CGRect(x: 0, y: 0, width: image.width, height: image.height)
        context.setFillColor(CGColor(gray: 1, alpha: 1))
        context.fill(bounds)
        context.draw(image, in: bounds)
        let data = NSMutableData()
        guard let flattened = context.makeImage(),
              let destination = CGImageDestinationCreateWithData(
                data, UTType.jpeg.identifier as CFString, 1, nil
              ) else {
            throw OutputError.encodingFailed
        }
        CGImageDestinationAddImage(destination, flattened, [
            kCGImageDestinationLossyCompressionQuality: 0.92
        ] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else {
            throw OutputError.encodingFailed
        }
        return data as Data
    }

    enum OutputError: LocalizedError {
        case invalidImage
        case encodingFailed
        case writeFailed(String)

        var errorDescription: String? {
            switch self {
            case .invalidImage: AppLanguage.current.text("error.imageInvalid")
            case .encodingFailed: AppLanguage.current.text("error.imageEncoding")
            case let .writeFailed(detail): AppLanguage.current.text("error.imageWrite", detail)
            }
        }
    }
}
