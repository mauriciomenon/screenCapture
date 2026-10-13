enum MenuBarAction: String, CaseIterable, Identifiable, Sendable {
    case disabled
    case imageRegion
    case imageWindow
    case imageDisplay
    case textRegion
    case textWindow
    case textDisplay

    var id: Self { self }

    var capture: (mode: CaptureMode, action: CaptureAction)? {
        switch self {
        case .disabled: nil
        case .imageRegion: (.region, .image)
        case .imageWindow: (.window, .image)
        case .imageDisplay: (.display, .image)
        case .textRegion: (.region, .text)
        case .textWindow: (.window, .text)
        case .textDisplay: (.display, .text)
        }
    }

    func title(in language: AppLanguage) -> String {
        guard let capture else { return language.text("clickAction.disabled") }
        let title = language.text(capture.action == .image ? "menu.image" : "menu.text")
        return "\(title): \(capture.mode.title(in: language))"
    }
}
