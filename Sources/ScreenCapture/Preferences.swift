import Foundation
import Observation

@MainActor
@Observable
final class Preferences {
    static let delays = [0, 3, 5, 10]
    @ObservationIgnored private let defaults: UserDefaults

    var delay: Int = 0 { didSet { defaults.set(delay, forKey: "delay") } }
    var format: CaptureFormat = .png { didSet { defaults.set(format.rawValue, forKey: "format") } }
    var copyImages = true { didSet { defaults.set(copyImages, forKey: "copyImages") } }
    var saveImages = true { didSet { defaults.set(saveImages, forKey: "saveImages") } }
    var directory: URL? { didSet { defaults.set(directory, forKey: "directory") } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: ["copyImages": true, "saveImages": true])
        let storedDelay = defaults.integer(forKey: "delay")
        delay = Self.delays.contains(storedDelay) ? storedDelay : 0
        format = CaptureFormat(rawValue: defaults.string(forKey: "format") ?? "") ?? .png
        copyImages = defaults.bool(forKey: "copyImages")
        saveImages = defaults.bool(forKey: "saveImages")
        directory = defaults.url(forKey: "directory")
    }
}
