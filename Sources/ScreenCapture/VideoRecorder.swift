import AVFoundation
import Darwin
import Foundation
import OSLog

enum VideoRecordingError: LocalizedError {
    case failed(Int32, String)
    case invalid

    var errorDescription: String? {
        switch self {
        case let .failed(status, detail): AppLanguage.current.text("error.videoFailed", status, detail)
        case .invalid: AppLanguage.current.text("error.videoInvalid")
        }
    }
}

@MainActor
final class VideoRecorder {
    private let executableURL: URL
    private var process: Process?
    private var countdown: Task<Void, Error>?
    private var stopRequested = false
    var isRunning: Bool { process != nil }

    init(executableURL: URL = URL(fileURLWithPath: "/usr/sbin/screencapture")) {
        self.executableURL = executableURL
    }

    func record(mode: CaptureMode, display: Int, delay: Int, to output: URL) async throws -> URL? {
        guard !isRunning else { throw CaptureError.busy }
        try Task.checkCancellation()
        guard !FileManager.default.fileExists(atPath: output.path) else {
            throw CocoaError(.fileWriteFileExists, userInfo: [NSFilePathErrorKey: output.path])
        }
        let command = Process()
        command.executableURL = executableURL
        command.standardOutput = FileHandle.nullDevice
        var arguments = ["-v", "-x", "-T0"]
        switch mode {
        case .region: arguments += ["-i", "-s"]
        case .window: arguments += ["-i", "-w"]
        case .display: arguments += ["-D\(display)"]
        }
        command.arguments = arguments + [output.path]
        process = command
        defer {
            process = nil
            countdown = nil
            stopRequested = false
        }
        return try await withTaskCancellationHandler {
            if delay > 0 {
                let timer = Task { try await Task.sleep(for: .seconds(delay)) }
                countdown = timer
                do { try await timer.value } catch is CancellationError { return nil }
                countdown = nil
            }
            guard !stopRequested, !Task.isCancelled else { return nil }
            return try await run(command, mode: mode, to: output)
        } onCancel: {
            Task { @MainActor in
                if self.process === command { self.stop() }
            }
        }
    }

    func stop() {
        guard let process, !stopRequested else { return }
        stopRequested = true
        countdown?.cancel()
        if process.isRunning { process.interrupt() }
    }

    private func run(_ command: Process, mode: CaptureMode, to output: URL) async throws -> URL? {
        let errorURL = output.appendingPathExtension("stderr")
        try Data().write(to: errorURL, options: .withoutOverwriting)
        let errorFile = try FileHandle(forWritingTo: errorURL)
        defer {
            do {
                try errorFile.close()
                try FileManager.default.removeItem(at: errorURL)
            } catch {
                Logger(subsystem: "com.mauriciomenon.ScreenCapture", category: "video")
                    .error("Falha ao limpar log temporario: \(error.localizedDescription)")
            }
        }
        command.standardError = errorFile
        let status: Int32 = try await withCheckedThrowingContinuation { continuation in
            command.terminationHandler = { completed in
                continuation.resume(returning: completed.terminationStatus)
            }
            do { try command.run() } catch { continuation.resume(throwing: error) }
        }
        let detail = try String(contentsOf: errorURL, encoding: .utf8)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let interrupted = stopRequested && command.terminationReason == .uncaughtSignal && status == SIGINT
        guard status == 0 || interrupted else { throw VideoRecordingError.failed(status, detail) }
        guard FileManager.default.fileExists(atPath: output.path) else {
            if stopRequested || mode != .display { return nil }
            throw VideoRecordingError.invalid
        }
        try await Self.validate(output)
        return output
    }

    static func validate(_ output: URL) async throws {
        let asset = AVURLAsset(url: output)
        let playable = try await asset.load(.isPlayable)
        let duration = try await asset.load(.duration)
        let tracks = try await asset.loadTracks(withMediaType: .video)
        guard playable, duration.isNumeric, duration.seconds > 0, !tracks.isEmpty else {
            throw VideoRecordingError.invalid
        }
    }
}
