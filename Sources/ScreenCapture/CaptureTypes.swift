import Foundation

enum CaptureMode: String, CaseIterable, Identifiable, Sendable {
    case region
    case window
    case display

    var id: Self { self }

    func title(in language: AppLanguage) -> String {
        switch self {
        case .region: language.text("mode.region")
        case .window: language.text("mode.window")
        case .display: language.text("mode.display")
        }
    }
}

enum CaptureFormat: String, CaseIterable, Identifiable, Sendable {
    case png
    case jpg

    var id: Self { self }
}

enum CaptureAction: String, CaseIterable, Sendable {
    case image
    case text
    case video
}

enum CaptureError: LocalizedError {
    case busy
    case permission
    case failed(Int32, String)
    case missingImage

    var errorDescription: String? {
        switch self {
        case .busy: AppLanguage.current.text("error.captureBusy")
        case .permission: AppLanguage.current.text("error.capturePermission")
        case let .failed(status, detail): AppLanguage.current.text("error.captureFailed", status, detail)
        case .missingImage: AppLanguage.current.text("error.captureMissingImage")
        }
    }
}
