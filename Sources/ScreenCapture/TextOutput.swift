import Foundation

nonisolated enum TextOutput {
    @concurrent
    static func save(_ text: String, alongside image: URL) async throws -> URL {
        try Task.checkCancellation()
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw OutputError.emptyText
        }
        let destination = image.deletingPathExtension().appendingPathExtension("txt")
        do {
            try Data(text.utf8).write(to: destination, options: .withoutOverwriting)
        } catch {
            throw OutputError.writeFailed(error.localizedDescription)
        }
        return destination
    }

    enum OutputError: LocalizedError {
        case emptyText
        case writeFailed(String)

        var errorDescription: String? {
            switch self {
            case .emptyText: "Nenhum texto encontrado para salvar."
            case let .writeFailed(detail): "Nao foi possivel salvar o texto. \(detail)"
            }
        }
    }
}
