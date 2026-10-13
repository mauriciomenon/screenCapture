import Foundation
import Vision
import os

nonisolated enum TextRecognition {
    @concurrent
    static func recognize(in source: URL, languages: [OCRLanguage] = OCRLanguage.allCases) async throws -> String {
        try Task.checkCancellation()
        guard !languages.isEmpty else { throw RecognitionError.missingLanguages }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = languages.map(\.rawValue)
        request.automaticallyDetectsLanguage = false
        let cancelled = OSAllocatedUnfairLock(initialState: false)
        request.progressHandler = { request, _, _ in
            if cancelled.withLock({ $0 }) { request.cancel() }
        }
        do {
            try await withTaskCancellationHandler {
                try Task.checkCancellation()
                try VNImageRequestHandler(url: source, options: [:]).perform([request])
            } onCancel: {
                cancelled.withLock { $0 = true }
            }
        } catch {
            try Task.checkCancellation()
            throw RecognitionError.failed(error.localizedDescription)
        }
        try Task.checkCancellation()
        let lines = (request.results ?? []).compactMap { observation -> TextLayout.Line? in
            guard let text = observation.topCandidates(1).first?.string else { return nil }
            return TextLayout.Line(text: text, bounds: observation.boundingBox)
        }
        return TextLayout.format(lines)
    }

    enum RecognitionError: LocalizedError {
        case missingLanguages
        case failed(String)

        var errorDescription: String? {
            switch self {
            case .missingLanguages: "Selecione pelo menos um idioma para reconhecer o texto."
            case let .failed(detail): "Nao foi possivel reconhecer o texto. \(detail)"
            }
        }
    }
}
