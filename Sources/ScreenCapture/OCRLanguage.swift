nonisolated enum OCRLanguage: String, CaseIterable, Identifiable, Sendable {
    case portuguese = "pt-BR"
    case spanish = "es-ES"
    case english = "en-US"

    var id: Self { self }

    var title: String {
        switch self {
        case .portuguese: "Portugues"
        case .spanish: "Espanhol"
        case .english: "Ingles"
        }
    }
}
