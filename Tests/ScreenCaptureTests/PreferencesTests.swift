import Foundation
import Testing
@testable import ScreenCapture

@Suite(.serialized)
@MainActor
struct PreferencesTests {
    @Test func migratesSixShortcutsWithoutOverwritingHumanChoices() throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        var legacy = Array(CaptureShortcut.defaults.prefix(6))
        legacy[0].keyCode = 21
        legacy[0].modifiers = 6144
        legacy[0].key = "4"
        let saved = try JSONEncoder().encode(legacy)
        defaults.set(saved, forKey: "shortcuts")

        let preferences = Preferences(defaults: defaults)
        #expect(Array(preferences.shortcuts.prefix(6)) == legacy)
        #expect(preferences.shortcuts.suffix(3).allSatisfy { $0.action == .video && !$0.isAssigned })
        #expect(defaults.data(forKey: "shortcuts") == saved)
        try preferences.setShortcuts(preferences.shortcuts)
        #expect(Preferences(defaults: defaults).shortcuts == preferences.shortcuts)
    }

    @Test func shortcutsPersistOnlyAfterSaveAndRestoreDefaults() throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = Preferences(defaults: defaults)
        var draft = preferences.shortcuts
        draft[3].modifiers = 256
        #expect(Preferences(defaults: defaults).shortcuts == CaptureShortcut.defaults)
        try preferences.setShortcuts(draft)
        #expect(Preferences(defaults: defaults).shortcuts == draft)
        var invalid = draft
        invalid[3].modifiers = invalid[0].modifiers
        #expect(throws: CaptureShortcut.ValidationError.duplicate) { try preferences.setShortcuts(invalid) }
        #expect(Preferences(defaults: defaults).shortcuts == draft)
        try preferences.setShortcuts(CaptureShortcut.defaults)
        #expect(Preferences(defaults: defaults).shortcuts == CaptureShortcut.defaults)
    }

    @Test func rejectsCorruptSavedShortcuts() throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(Data("invalid json".utf8), forKey: "shortcuts")
        #expect(Preferences(defaults: defaults).shortcuts == CaptureShortcut.defaults)
        var invalid = CaptureShortcut.defaults
        invalid[0].modifiers = 0
        defaults.set(try JSONEncoder().encode(invalid), forKey: "shortcuts")
        #expect(Preferences(defaults: defaults).shortcuts == CaptureShortcut.defaults)
    }

    @Test func persistsChoicesAcrossLaunches() throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = Preferences(defaults: defaults)
        #expect(preferences.format == .png)
        #expect(preferences.menuBarIcon == .standard)
        #expect(preferences.menuBarAction == .disabled)
        #expect(preferences.menuBarAction.capture == nil)
        #expect(preferences.copyImages && preferences.saveImages)
        #expect(preferences.copyText && preferences.saveText)
        #expect(preferences.languages == OCRLanguage.allCases)
        #expect(preferences.appLanguage == .portuguese)
        #expect(preferences.directory == nil)
        preferences.delay = 10
        preferences.format = .jpg
        preferences.copyImages = false
        preferences.saveImages = false
        preferences.copyText = false
        preferences.saveText = false
        preferences.appLanguage = .english
        preferences.setLanguage(.english, selected: false)
        preferences.displayID = 42
        preferences.directory = URL(fileURLWithPath: "/tmp/Capturas com espacos")

        let restored = Preferences(defaults: defaults)
        #expect(restored.delay == 10)
        #expect(restored.format == .jpg)
        #expect(!restored.copyImages && !restored.saveImages)
        #expect(!restored.copyText && !restored.saveText)
        #expect(restored.appLanguage == .english)
        #expect(defaults.stringArray(forKey: "AppleLanguages") == ["en-US"])
        #expect(restored.languages == [.portuguese, .spanish])
        #expect(restored.displayID == nil)
        #expect(restored.directory == preferences.directory)
    }

    @Test func unsupportedValuesUseDocumentedDefaults() throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(27, forKey: "delay")
        defaults.set("gif", forKey: "format")
        defaults.set("fr-FR", forKey: "appLanguage")
        defaults.set("removed-icon", forKey: "menuBarIcon")
        defaults.set("removed-action", forKey: "menuBarAction")
        let preferences = Preferences(defaults: defaults)
        #expect(preferences.delay == 0)
        #expect(preferences.format == .png)
        #expect(preferences.appLanguage == .portuguese)
        #expect(preferences.menuBarIcon == .standard)
        #expect(preferences.menuBarAction == .disabled)
        #expect(defaults.stringArray(forKey: "AppleLanguages") == ["pt-BR"])
    }

    @Test(arguments: MenuBarIcon.allCases)
    func menuBarIconPersistsWithoutChangingCapturePreferences(_ icon: MenuBarIcon) throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = Preferences(defaults: defaults)
        preferences.delay = 5
        preferences.format = .jpg
        preferences.menuBarIcon = icon

        let restored = Preferences(defaults: defaults)
        #expect(restored.menuBarIcon == icon)
        #expect(restored.delay == 5)
        #expect(restored.format == .jpg)
        #expect(restored.shortcuts == preferences.shortcuts)
        preferences.menuBarIcon = .standard
        #expect(Preferences(defaults: defaults).menuBarIcon == .standard)
    }

    @Test(arguments: MenuBarAction.allCases)
    func menuBarActionPersistsWithoutChangingOtherPreferences(_ action: MenuBarAction) throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = Preferences(defaults: defaults)
        preferences.delay = 3
        preferences.format = .jpg
        preferences.menuBarIcon = .lens
        preferences.appLanguage = .spanish
        preferences.copyImages = false
        preferences.saveImages = false
        preferences.copyText = false
        preferences.saveText = false
        preferences.setLanguage(.english, selected: false)
        preferences.directory = URL(fileURLWithPath: "/tmp/ScreenCapture-click-test")
        var shortcuts = CaptureShortcut.defaults
        shortcuts[0].modifiers = 256
        try preferences.setShortcuts(shortcuts)

        preferences.menuBarAction = action
        let restored = Preferences(defaults: defaults)
        #expect(defaults.string(forKey: "menuBarAction") == action.rawValue)
        #expect(restored.menuBarAction == action)
        #expect(restored.delay == 3)
        #expect(restored.format == .jpg)
        #expect(restored.menuBarIcon == .lens)
        #expect(restored.appLanguage == .spanish)
        #expect(!restored.copyImages && !restored.saveImages)
        #expect(!restored.copyText && !restored.saveText)
        #expect(restored.languages == [.portuguese, .spanish])
        #expect(restored.directory == preferences.directory)
        #expect(restored.shortcuts == shortcuts)
    }

    @Test(arguments: [
        (MenuBarAction.imageRegion, CaptureMode.region, CaptureAction.image),
        (.imageWindow, .window, .image),
        (.imageDisplay, .display, .image),
        (.textRegion, .region, .text),
        (.textWindow, .window, .text),
        (.textDisplay, .display, .text)
    ])
    func menuBarActionsMapToCapture(_ action: MenuBarAction, mode: CaptureMode, captureAction: CaptureAction) throws {
        let capture = try #require(action.capture)
        #expect(capture.mode == mode)
        #expect(capture.action == captureAction)
    }

    @Test(arguments: AppLanguage.allCases)
    func appLanguagePersistsWithoutChangingOCR(_ language: AppLanguage) throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = Preferences(defaults: defaults)
        preferences.setLanguage(.spanish, selected: false)
        preferences.setLanguage(.english, selected: false)

        preferences.appLanguage = language
        let restored = Preferences(defaults: defaults)
        #expect(restored.appLanguage == language)
        #expect(restored.languages == [.portuguese])
        #expect(defaults.stringArray(forKey: "languages") == ["pt-BR"])
        #expect(defaults.stringArray(forKey: "AppleLanguages") == [language.rawValue])

        restored.setLanguage(.spanish, selected: true)
        #expect(restored.appLanguage == language)
        #expect(restored.languages == [.portuguese, .spanish])
    }

    @Test func keepsAtLeastOneSelectedLanguage() throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = Preferences(defaults: defaults)

        preferences.setLanguage(.english, selected: false)
        preferences.setLanguage(.spanish, selected: false)
        #expect(preferences.languages == [.portuguese])
        preferences.setLanguage(.portuguese, selected: false)
        #expect(preferences.languages == [.portuguese])
        #expect(Preferences(defaults: defaults).languages == [.portuguese])

        preferences.setLanguage(.spanish, selected: true)
        preferences.setLanguage(.english, selected: true)
        preferences.setLanguage(.english, selected: true)
        #expect(preferences.languages == OCRLanguage.allCases)
    }

    @Test(arguments: [[], ["unknown"], ["es-ES", "es-ES", "unknown"]])
    func normalizesStoredLanguages(_ stored: [String]) throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(stored, forKey: "languages")
        let expected: [OCRLanguage] = stored.contains("es-ES") ? [.spanish] : OCRLanguage.allCases
        #expect(Preferences(defaults: defaults).languages == expected)
    }
}
