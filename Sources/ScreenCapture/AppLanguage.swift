import Foundation

nonisolated enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case portuguese = "pt-BR"
    case english = "en-US"
    case spanish = "es-AR"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .portuguese: "Portugu\u{00EA}s (Brasil)"
        case .english: "English (US)"
        case .spanish: "Espa\u{00F1}ol (Argentina)"
        }
    }

    static var current: AppLanguage {
        AppLanguage(rawValue: UserDefaults.standard.string(forKey: "appLanguage") ?? "") ?? .portuguese
    }

    private static let bundles: [AppLanguage: Bundle] = Dictionary(uniqueKeysWithValues: allCases.map { language in
        guard let url = Bundle.module.url(forResource: language.rawValue.lowercased(), withExtension: "lproj"),
              let bundle = Bundle(url: url) else {
            preconditionFailure("Traducao ausente: \(language.rawValue)")
        }
        return (language, bundle)
    })

    var bundle: Bundle {
        guard let bundle = Self.bundles[self] else {
            preconditionFailure("Traducao ausente: \(rawValue)")
        }
        return bundle
    }

    func text(_ key: String, _ arguments: CVarArg...) -> String {
        let format = bundle.localizedString(forKey: key, value: nil, table: nil)
        return String(format: format, locale: Locale(identifier: rawValue), arguments: arguments)
    }
}
