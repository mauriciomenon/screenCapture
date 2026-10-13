nonisolated enum OCRLanguage: String, CaseIterable, Identifiable, Sendable {
    case portuguese = "pt-BR"
    case spanish = "es-ES"
    case english = "en-US"

    var id: Self { self }

    func title(in language: AppLanguage) -> String {
        switch self {
        case .portuguese: language.text("language.portuguese")
        case .spanish: language.text("language.spanish")
        case .english: language.text("language.english")
        }
    }
}
