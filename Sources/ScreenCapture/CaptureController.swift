import AppKit
import Observation
import OSLog

@MainActor
@Observable
final class CaptureController {
    let preferences = Preferences()
    private(set) var isBusy = false
    private(set) var status = "Pronto"
    @ObservationIgnored private let service = CaptureService()
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private let logger = Logger(subsystem: "com.mauriciomenon.ScreenCapture", category: "app")

    func chooseDirectory() {
        let panel = NSOpenPanel()
        panel.title = "Pasta para salvar capturas"
        panel.message = "Downloads e a sugestao inicial. Escolha onde salvar suas capturas."
        panel.prompt = "Usar esta pasta"
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        panel.directoryURL = preferences.directory ?? URL.downloadsDirectory
        NSApp.activate(ignoringOtherApps: true)
        if panel.runModal() == .OK, let directory = panel.url {
            preferences.directory = directory
            preferences.saveImages = true
            status = "Destino: \(directory.lastPathComponent)"
        } else if preferences.directory == nil {
            preferences.saveImages = false
            preferences.copyImages = true
            status = "Sem pasta escolhida. Capturas serao apenas copiadas."
        }
    }

    func start(_ mode: CaptureMode, action: CaptureAction, display: Int = 1) {
        guard !isBusy else { return }
        guard action == .image || preferences.copyText || preferences.saveText else {
            report("Ative copiar texto ou salvar texto nos ajustes.")
            return
        }
        if preferences.directory == nil, action == .text || preferences.saveImages {
            chooseDirectory()
        }
        if action == .text, preferences.directory == nil {
            report("Escolha uma pasta para preservar a captura original e o texto.")
            return
        }
        guard action == .text || preferences.copyImages || preferences.saveImages else {
            report("Ative copiar imagem ou salvar automaticamente.")
            return
        }
        guard CGPreflightScreenCaptureAccess() || CGRequestScreenCaptureAccess() else {
            report(CaptureError.permission.localizedDescription, privacySettings: true)
            return
        }
        isBusy = true
        task = Task {
            defer {
                isBusy = false
                task = nil
            }
            await performCapture(mode, action: action, display: display)
        }
    }

    private func performCapture(_ mode: CaptureMode, action: CaptureAction, display: Int) async {
        let temporary = FileManager.default.temporaryDirectory
            .appendingPathComponent("ScreenCapture-\(UUID().uuidString)", isDirectory: true)
        var created = false
        defer {
            if created {
                do {
                    try FileManager.default.removeItem(at: temporary)
                } catch {
                    report("Falha ao remover captura temporaria: \(error.localizedDescription)")
                }
            }
        }
        do {
            try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: false)
            created = true
            let source = temporary.appendingPathComponent("capture.png")
            let delay = preferences.delay
            status = delay == 0 ? "Selecione o conteudo para capturar." : "Captura com atraso de \(delay) segundos."
            try await service.capture(mode: mode, display: display, delay: delay, to: source)
            try Task.checkCancellation()
            if action == .text {
                if let directory = preferences.directory { try await recognizeText(source, directory: directory) }
            } else {
                await deliverImage(source, copy: preferences.copyImages, save: preferences.saveImages,
                                   directory: preferences.directory, format: preferences.format)
            }
        } catch is CancellationError {
            status = "Captura cancelada."
        } catch {
            report(error.localizedDescription)
        }
    }

    private func recognizeText(_ source: URL, directory: URL) async throws {
        let original = try await ImageOutput.save(source: source, directory: directory, format: .png)
        status = "Reconhecendo texto..."
        let text = try await TextRecognition.recognize(in: original, languages: preferences.languages)
        try Task.checkCancellation()
        guard !text.isEmpty else {
            status = "Sem texto. Captura preservada."
            return
        }
        var completed: [String] = []
        var failures: [String] = []
        if preferences.saveText {
            do {
                _ = try await TextOutput.save(text, alongside: original)
                completed.append("Texto salvo.")
            } catch is CancellationError {
                throw CancellationError()
            } catch { failures.append(error.localizedDescription) }
        }
        try Task.checkCancellation()
        if preferences.copyText {
            do {
                if try ClipboardOutput.copyText(text) { completed.append("Texto copiado.") }
            } catch { failures.append("Falha ao copiar: \(error.localizedDescription)") }
        }
        status = completed.isEmpty ? "Captura preservada." : completed.joined(separator: " ")
        if !failures.isEmpty {
            report((completed + ["Captura original preservada."] + failures).joined(separator: "\n"))
        }
    }

    private func deliverImage(_ source: URL, copy: Bool, save: Bool,
                              directory: URL?, format: CaptureFormat) async {
        var completed: [String] = []
        var failures: [String] = []
        if save, let directory {
            do {
                _ = try await ImageOutput.save(source: source, directory: directory, format: format)
                completed.append("Imagem salva.")
            } catch is CancellationError {
                completed.append("Captura cancelada.")
            } catch { failures.append("Falha ao salvar: \(error.localizedDescription)") }
        }
        if copy, !Task.isCancelled {
            do {
                let data = try await Task.detached(priority: .userInitiated) { try Data(contentsOf: source) }.value
                try Task.checkCancellation()
                try ClipboardOutput.copyImage(data)
                completed.append("Imagem copiada.")
            } catch is CancellationError {
                completed.append("Copia cancelada.")
            } catch { failures.append("Falha ao copiar: \(error.localizedDescription)") }
        }
        if completed.isEmpty, failures.isEmpty {
            completed.append(Task.isCancelled ? "Captura cancelada." : "Nenhuma saida foi selecionada.")
        }
        status = completed.joined(separator: " ")
        if !failures.isEmpty { report((completed + failures).joined(separator: "\n")) }
    }

    func cancel() {
        task?.cancel()
        service.cancel()
        status = "Cancelando..."
    }

    func cancelAndWait() async {
        let running = task
        cancel()
        await running?.value
    }

    func openDirectory() {
        if let directory = preferences.directory, !NSWorkspace.shared.open(directory) {
            report("Nao foi possivel abrir a pasta de capturas.")
        }
    }

    func openPrivacySettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"),
              NSWorkspace.shared.open(url) else {
            report("Abra Ajustes do Sistema > Privacidade e Seguranca > Gravacao de Tela.")
            return
        }
    }

    private func report(_ message: String, privacySettings: Bool = false) {
        status = "Operacao nao concluida."
        logger.error("\(message, privacy: .public)")
        let alert = NSAlert()
        alert.messageText = "ScreenCapture"
        alert.informativeText = message
        alert.addButton(withTitle: "OK")
        if privacySettings { alert.addButton(withTitle: "Abrir Ajustes") }
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertSecondButtonReturn { openPrivacySettings() }
    }
}
