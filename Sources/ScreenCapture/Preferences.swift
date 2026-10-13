import Foundation
import Observation
import OSLog

@MainActor
@Observable
final class Preferences {
    static let delays = [0, 3, 5, 10]
    @ObservationIgnored private let defaults: UserDefaults

    var appLanguage: AppLanguage = .portuguese {
        didSet {
            defaults.set(appLanguage.rawValue, forKey: "appLanguage")
            defaults.set([appLanguage.rawValue], forKey: "AppleLanguages")
        }
    }
    var delay: Int = 0 { didSet { defaults.set(delay, forKey: "delay") } }
    var format: CaptureFormat = .png { didSet { defaults.set(format.rawValue, forKey: "format") } }
    var menuBarIcon: MenuBarIcon = .standard {
        didSet { defaults.set(menuBarIcon.rawValue, forKey: "menuBarIcon") }
    }
    var menuBarAction: MenuBarAction = .disabled {
        didSet { defaults.set(menuBarAction.rawValue, forKey: "menuBarAction") }
    }
    var copyImages = true { didSet { defaults.set(copyImages, forKey: "copyImages") } }
    var saveImages = true { didSet { defaults.set(saveImages, forKey: "saveImages") } }
    var copyText = true { didSet { defaults.set(copyText, forKey: "copyText") } }
    var saveText = true { didSet { defaults.set(saveText, forKey: "saveText") } }
    private(set) var languages = OCRLanguage.allCases {
        didSet { defaults.set(languages.map(\.rawValue), forKey: "languages") }
    }
    var displayID: UInt32?
    var directory: URL? { didSet { defaults.set(directory, forKey: "directory") } }
    private(set) var shortcuts = CaptureShortcut.defaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: ["copyImages": true, "saveImages": true, "copyText": true, "saveText": true])
        appLanguage = AppLanguage(rawValue: defaults.string(forKey: "appLanguage") ?? "") ?? .portuguese
        defaults.set([appLanguage.rawValue], forKey: "AppleLanguages")
        let storedDelay = defaults.integer(forKey: "delay")
        delay = Self.delays.contains(storedDelay) ? storedDelay : 0
        format = CaptureFormat(rawValue: defaults.string(forKey: "format") ?? "") ?? .png
        menuBarIcon = MenuBarIcon(rawValue: defaults.string(forKey: "menuBarIcon") ?? "") ?? .standard
        menuBarAction = MenuBarAction(rawValue: defaults.string(forKey: "menuBarAction") ?? "") ?? .disabled
        copyImages = defaults.bool(forKey: "copyImages")
        saveImages = defaults.bool(forKey: "saveImages")
        copyText = defaults.bool(forKey: "copyText")
        saveText = defaults.bool(forKey: "saveText")
        let storedLanguages = defaults.stringArray(forKey: "languages") ?? []
        let selectedLanguages = OCRLanguage.allCases.filter { storedLanguages.contains($0.rawValue) }
        languages = selectedLanguages.isEmpty ? OCRLanguage.allCases : selectedLanguages
        directory = defaults.url(forKey: "directory")
        if let data = defaults.data(forKey: "shortcuts") {
            do {
                var saved = try JSONDecoder().decode([CaptureShortcut].self, from: data)
                let legacyDefaults = CaptureShortcut.defaults.filter { $0.action != .video }
                if saved.map(\.id) == legacyDefaults.map(\.id) {
                    saved += CaptureShortcut.defaults.filter { $0.action == .video }
                }
                try CaptureShortcut.validate(saved)
                shortcuts = saved
            } catch {
                Logger(subsystem: "com.mauriciomenon.ScreenCapture", category: "preferences")
                    .error("Atalhos salvos invalidos; usando padroes: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    func setShortcuts(_ shortcuts: [CaptureShortcut]) throws {
        try CaptureShortcut.validate(shortcuts)
        let data = try JSONEncoder().encode(shortcuts)
        defaults.set(data, forKey: "shortcuts")
        self.shortcuts = shortcuts
    }

    func setLanguage(_ language: OCRLanguage, selected: Bool) {
        guard selected || languages.count > 1 else { return }
        languages = OCRLanguage.allCases.filter {
            $0 == language ? selected : languages.contains($0)
        }
    }
}
