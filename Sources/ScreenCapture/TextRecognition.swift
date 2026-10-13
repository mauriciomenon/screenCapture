import Foundation
import Vision

nonisolated enum TextRecognition {
    @concurrent
    static func recognize(in source: URL) async throws -> String {
        try Task.checkCancellation()
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.automaticallyDetectsLanguage = true
        do {
            try VNImageRequestHandler(url: source, options: [:]).perform([request])
        } catch {
            throw RecognitionError.failed(error.localizedDescription)
        }
        try Task.checkCancellation()
        return (request.results ?? [])
            .compactMap { $0.topCandidates(1).first?.string }
            .joined(separator: "\n")
    }

    enum RecognitionError: LocalizedError {
        case failed(String)

        var errorDescription: String? {
            switch self {
            case let .failed(detail): "Nao foi possivel reconhecer o texto. \(detail)"
            }
        }
    }
}
