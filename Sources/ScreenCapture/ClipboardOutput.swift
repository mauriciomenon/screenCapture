import AppKit
import ImageIO
import UniformTypeIdentifiers

@MainActor
enum ClipboardOutput {
    static func copyText(_ text: String, to pasteboard: NSPasteboard = .general) throws -> Bool {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        pasteboard.clearContents()
        guard pasteboard.setString(text, forType: .string) else { throw CocoaError(.fileWriteUnknown) }
        return true
    }

    static func copyImage(_ data: Data, to pasteboard: NSPasteboard = .general) throws {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              CGImageSourceGetType(source) as String? == UTType.png.identifier,
              CGImageSourceGetStatus(source) == .statusComplete else {
            throw CaptureError.missingImage
        }
        pasteboard.clearContents()
        guard pasteboard.setData(data, forType: .png) else { throw CocoaError(.fileWriteUnknown) }
    }
}
