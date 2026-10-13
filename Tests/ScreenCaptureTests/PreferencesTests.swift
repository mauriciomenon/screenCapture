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
        #expect(preferences.directory == nil)
        preferences.delay = 10
        preferences.format = .jpg
        preferences.copyImages = false
        preferences.saveImages = false
        preferences.directory = URL(fileURLWithPath: "/tmp/Capturas com espacos")

        let restored = Preferences(defaults: defaults)
        #expect(restored.delay == 10)
        #expect(restored.format == .jpg)
        #expect(!restored.copyImages && !restored.saveImages)
        #expect(restored.directory == preferences.directory)
    }

    @Test func unsupportedValuesUseDocumentedDefaults() throws {
        let suite = "ScreenCaptureTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(27, forKey: "delay")
        defaults.set("gif", forKey: "format")
        let preferences = Preferences(defaults: defaults)
        #expect(preferences.delay == 0)
        #expect(preferences.format == .png)
    }
}
