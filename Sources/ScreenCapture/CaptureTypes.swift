import Foundation

enum CaptureMode: String, CaseIterable, Identifiable, Sendable {
    case region
    case window
    case display

    var id: Self { self }

    var title: String {
        switch self {
        case .region: "Área da tela"
        case .window: "Janela"
        case .display: "Tela inteira"
        }
    }
}

enum CaptureFormat: String, CaseIterable, Identifiable, Sendable {
    case png
    case jpg

    var id: Self { self }
}

enum CaptureAction: Sendable {
    case image
    case text
}

enum CaptureError: LocalizedError {
    case busy
    case permission
    case failed(Int32, String)
    case missingImage

    var errorDescription: String? {
        switch self {
        case .busy: "Uma captura ja esta em andamento."
        case .permission: "Autorize ScreenCapture em Ajustes do Sistema > Privacidade e Seguranca > Gravacao de Tela."
        case let .failed(status, detail): "A captura falhou (\(status)). \(detail)"
        case .missingImage: "A captura nao produziu uma imagem."
        }
    }
}
