import Foundation
import OSLog

@MainActor
final class CaptureService {
    private let executableURL: URL
    private var process: Process?
    private var cancelled = false
    var isRunning: Bool { process != nil }

    init(executableURL: URL = URL(fileURLWithPath: "/usr/sbin/screencapture")) {
        self.executableURL = executableURL
    }

    func capture(mode: CaptureMode, display: Int, delay: Int, to output: URL) async throws {
        guard !isRunning else { throw CaptureError.busy }
        try Task.checkCancellation()
        let errorURL = output.appendingPathExtension("stderr")
        try Data().write(to: errorURL, options: .withoutOverwriting)
        let errorFile = try FileHandle(forWritingTo: errorURL)
        defer {
            process = nil
            cancelled = false
            do {
                try errorFile.close()
                try FileManager.default.removeItem(at: errorURL)
            } catch {
                Logger(subsystem: "com.mauriciomenon.ScreenCapture", category: "capture")
                    .error("Falha ao limpar log temporario: \(error.localizedDescription)")
            }
        }

        let command = Process()
        command.executableURL = executableURL
        command.standardError = errorFile
        command.standardOutput = FileHandle.nullDevice
        var arguments = ["-x", "-T\(delay)", "-t", "png"]
        switch mode {
        case .region: arguments += ["-i", "-s"]
        case .window: arguments += ["-i", "-w"]
        case .display: arguments += ["-D\(display)"]
        }
        command.arguments = arguments + [output.path]
        let status: Int32 = try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                command.terminationHandler = { completed in
                    continuation.resume(returning: completed.terminationStatus)
                }
                do {
                    try command.run()
                    process = command
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        } onCancel: {
            Task { @MainActor in
                if self.process === command { self.cancel() }
            }
        }
        if cancelled { throw CancellationError() }
        try Task.checkCancellation()
        let detail = try String(contentsOf: errorURL, encoding: .utf8)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard status == 0 else { throw CaptureError.failed(status, detail) }
        guard FileManager.default.fileExists(atPath: output.path) else { throw CaptureError.missingImage }
    }

    func cancel() {
        guard let process, process.isRunning else { return }
        cancelled = true
        process.terminate()
    }
}
