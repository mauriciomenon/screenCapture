import AppKit
import Observation
import OSLog

@MainActor
@Observable
final class CaptureController {
    let preferences = Preferences()
    private(set) var isBusy = false
    private(set) var isVideoCapture = false
    private(set) var status = AppLanguage.current.text("status.ready")
    @ObservationIgnored private let service = CaptureService()
    @ObservationIgnored private let videoRecorder = VideoRecorder()
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private let logger = Logger(subsystem: "com.mauriciomenon.ScreenCapture", category: "app")
    private var language: AppLanguage { preferences.appLanguage }

    func setAppLanguage(_ language: AppLanguage) {
        preferences.appLanguage = language
        status = language.text("status.ready")
    }

    func showAbout() {
        do {
            guard let url = language.bundle.url(forResource: "Credits", withExtension: "rtf") else {
                throw CocoaError(.fileReadNoSuchFile, userInfo: [NSFilePathErrorKey: "Credits.rtf"])
            }
            let credits = try NSAttributedString(
                url: url, options: [.documentType: NSAttributedString.DocumentType.rtf], documentAttributes: nil
            )
            NSApp.orderFrontStandardAboutPanel(options: [.credits: credits, .version: ""])
            NSApp.activate(ignoringOtherApps: true)
        } catch {
            report(error.localizedDescription)
        }
    }

    func chooseDirectory() {
        let panel = NSOpenPanel()
        panel.title = language.text("folder.title")
        panel.message = language.text("folder.message")
        panel.prompt = language.text("folder.confirm")
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        panel.directoryURL = preferences.directory ?? URL.downloadsDirectory
        NSApp.activate(ignoringOtherApps: true)
        if panel.runModal() == .OK, let directory = panel.url {
            preferences.directory = directory
            preferences.saveImages = true
            status = language.text("status.destination", directory.lastPathComponent)
        } else if preferences.directory == nil {
            preferences.saveImages = false
            preferences.copyImages = true
            status = language.text("status.noFolder")
        }
    }

    func start(_ mode: CaptureMode, action: CaptureAction, display: Int = 1) {
        if action == .video { return startVideo(mode, display: display) }
        guard !isBusy else { return }
        guard action == .image || preferences.copyText || preferences.saveText else {
            report(language.text("error.enableTextOutput"))
            return
        }
        if preferences.directory == nil, action == .text || preferences.saveImages {
            chooseDirectory()
        }
        if action == .text, preferences.directory == nil {
            report(language.text("error.chooseFolder"))
            return
        }
        guard action == .text || preferences.copyImages || preferences.saveImages else {
            report(language.text("error.enableImageOutput"))
            return
        }
        guard requestCaptureAccess() else { return }
        isBusy = true
        task = Task {
            defer {
                isBusy = false
                task = nil
            }
            await performCapture(mode, action: action, display: display)
        }
    }

    func startVideo(_ mode: CaptureMode, display: Int = 1) {
        guard !isBusy else { return }
        if #unavailable(macOS 26), mode == .window {
            report(language.text("video.windowRequirement"))
            return
        }
        if preferences.directory == nil { chooseDirectory() }
        guard let directory = preferences.directory else { return }
        guard requestCaptureAccess() else { return }
        isBusy = true
        isVideoCapture = true
        let date = Date().formatted(.iso8601.year().month().day().dateSeparator(.dash)
            .time(includingFractionalSeconds: false).timeSeparator(.omitted))
        let output = directory.appendingPathComponent("Video-\(date)-\(UUID().uuidString.prefix(8)).mov")
        let delay = preferences.delay
        status = delay == 0 ? language.text("status.videoActive") : language.text("status.videoDelayed", delay)
        task = Task {
            defer {
                isBusy = false
                isVideoCapture = false
                task = nil
            }
            do {
                let saved = try await videoRecorder.record(mode: mode, display: display, delay: delay, to: output)
                status = language.text(saved == nil ? "status.cancelled" : "status.videoSaved")
            } catch is CancellationError {
                status = language.text("status.cancelled")
            } catch {
                report(error.localizedDescription)
            }
        }
    }

    func stopVideo() {
        guard isVideoCapture else { return }
        status = language.text("status.videoFinishing")
        if !videoRecorder.isRunning { task?.cancel() }
        videoRecorder.stop()
    }

    private func requestCaptureAccess() -> Bool {
        guard CGPreflightScreenCaptureAccess() || CGRequestScreenCaptureAccess() else {
            report(CaptureError.permission.localizedDescription, privacySettings: true)
            return false
        }
        return true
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
                    report(language.text("error.removeTemporary", error.localizedDescription))
                }
            }
        }
        do {
            try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: false)
            created = true
            let source = temporary.appendingPathComponent("capture.png")
            let delay = preferences.delay
            status = delay == 0 ? language.text("status.selectContent") : language.text("status.delayed", delay)
            try await service.capture(mode: mode, display: display, delay: delay, to: source)
            try Task.checkCancellation()
            if action == .text {
                if let directory = preferences.directory { try await recognizeText(source, directory: directory) }
            } else {
                await deliverImage(source, copy: preferences.copyImages, save: preferences.saveImages,
                                   directory: preferences.directory, format: preferences.format)
            }
        } catch is CancellationError {
            status = language.text("status.cancelled")
        } catch {
            report(error.localizedDescription)
        }
    }

    private func recognizeText(_ source: URL, directory: URL) async throws {
        let original = try await ImageOutput.save(source: source, directory: directory, format: .png)
        status = language.text("status.recognizing")
        let text = try await TextRecognition.recognize(in: original, languages: preferences.languages)
        try Task.checkCancellation()
        guard !text.isEmpty else {
            status = language.text("status.noText")
            return
        }
        var completed: [String] = []
        var failures: [String] = []
        if preferences.saveText {
            do {
                _ = try await TextOutput.save(text, alongside: original)
                completed.append(language.text("status.textSaved"))
            } catch is CancellationError {
                throw CancellationError()
            } catch { failures.append(error.localizedDescription) }
        }
        try Task.checkCancellation()
        if preferences.copyText {
            do {
                if try ClipboardOutput.copyText(text) { completed.append(language.text("status.textCopied")) }
            } catch { failures.append(language.text("error.copy", error.localizedDescription)) }
        }
        status = completed.isEmpty ? language.text("status.imagePreserved") : completed.joined(separator: " ")
        if !failures.isEmpty {
            report((completed + [language.text("status.originalPreserved")] + failures).joined(separator: "\n"))
        }
    }

    private func deliverImage(_ source: URL, copy: Bool, save: Bool,
                              directory: URL?, format: CaptureFormat) async {
        var completed: [String] = []
        var failures: [String] = []
        if save, let directory {
            do {
                _ = try await ImageOutput.save(source: source, directory: directory, format: format)
                completed.append(language.text("status.imageSaved"))
            } catch is CancellationError {
                completed.append(language.text("status.cancelled"))
            } catch { failures.append(language.text("error.save", error.localizedDescription)) }
        }
        if copy, !Task.isCancelled {
            do {
                let data = try await Task.detached(priority: .userInitiated) { try Data(contentsOf: source) }.value
                try Task.checkCancellation()
                try ClipboardOutput.copyImage(data)
                completed.append(language.text("status.imageCopied"))
            } catch is CancellationError {
                completed.append(language.text("status.copyCancelled"))
            } catch { failures.append(language.text("error.copy", error.localizedDescription)) }
        }
        if completed.isEmpty, failures.isEmpty {
            completed.append(language.text(Task.isCancelled ? "status.cancelled" : "status.noOutput"))
        }
        status = completed.joined(separator: " ")
        if !failures.isEmpty { report((completed + failures).joined(separator: "\n")) }
    }

    func cancel() {
        if isVideoCapture {
            stopVideo()
            return
        }
        task?.cancel()
        service.cancel()
        status = language.text("status.cancelling")
    }

    func cancelAndWait() async {
        let running = task
        cancel()
        await running?.value
    }

    func openDirectory() {
        if let directory = preferences.directory, !NSWorkspace.shared.open(directory) {
            report(language.text("error.openFolder"))
        }
    }

    func openPrivacySettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"),
              NSWorkspace.shared.open(url) else {
            report(language.text("error.openPrivacySettings"))
            return
        }
    }

    private func report(_ message: String, privacySettings: Bool = false) {
        status = language.text("status.incomplete")
        logger.error("\(message, privacy: .public)")
        let alert = NSAlert()
        alert.messageText = "ScreenCapture"
        alert.informativeText = message
        alert.addButton(withTitle: "OK")
        if privacySettings { alert.addButton(withTitle: language.text("action.openSettings")) }
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertSecondButtonReturn { openPrivacySettings() }
    }
}
