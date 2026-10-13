import Foundation
import Testing
@testable import ScreenCapture

@Suite(.serialized)
@MainActor
struct PreferencesTests {
    @Test func persistsChoicesAcrossLaunches() throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = Preferences(defaults: defaults)
        #expect(preferences.format == .png)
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
        let preferences = Preferences(defaults: defaults)
        #expect(preferences.delay == 0)
        #expect(preferences.format == .png)
        #expect(preferences.appLanguage == .portuguese)
        #expect(defaults.stringArray(forKey: "AppleLanguages") == ["pt-BR"])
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
