enum MenuBarIcon: String, CaseIterable, Identifiable, Sendable {
    case standard
    case camera
    case cameraFilled
    case aperture
    case lens

    var id: Self { self }

    var symbolName: String {
        switch self {
        case .standard: "camera.viewfinder"
        case .camera: "camera"
        case .cameraFilled: "camera.fill"
        case .aperture: "camera.aperture"
        case .lens: "camera.metering.center.weighted"
        }
    }

    func title(in language: AppLanguage) -> String {
        language.text("icon.\(rawValue)")
    }
}
