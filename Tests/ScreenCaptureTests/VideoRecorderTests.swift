import AVFoundation
import Foundation
import Testing
@testable import ScreenCapture

@Suite(.serialized)
@MainActor
struct VideoRecorderTests {
    @Test func reportsProcessFailureAndCleansLog() async throws {
        try await withDirectory { directory in
            let executable = try script(in: directory, body: "echo video-failure >&2\nexit 12")
            let recorder = VideoRecorder(executableURL: executable)
            let output = directory.appendingPathComponent("failure.mov")
            do {
                _ = try await recorder.record(mode: .display, display: 1, delay: 0, to: output)
                Issue.record("O processo que falhou foi aceito.")
            } catch VideoRecordingError.failed(let status, let detail) {
                #expect(status == 12)
                #expect(detail == "video-failure")
            }
            #expect(!recorder.isRunning)
            #expect(!FileManager.default.fileExists(atPath: output.appendingPathExtension("stderr").path))
        }
    }

    @Test func rejectsInvalidMovieAndPreservesIt() async throws {
        try await withDirectory { directory in
            let executable = try script(in: directory, body: "printf invalid > \"$output\"")
            let recorder = VideoRecorder(executableURL: executable)
            let output = directory.appendingPathComponent("invalid.mov")
            await #expect(throws: (any Error).self) {
                _ = try await recorder.record(mode: .display, display: 1, delay: 0, to: output)
            }
            #expect(try String(contentsOf: output, encoding: .utf8) == "invalid")
            #expect(!recorder.isRunning)
        }
    }

    @Test(arguments: [CaptureMode.region, .window, .display])
    func distinguishesSelectionCancellationFromMissingVideo(mode: CaptureMode) async throws {
        try await withDirectory { directory in
            let recorder = VideoRecorder(executableURL: URL(fileURLWithPath: "/usr/bin/true"))
            let output = directory.appendingPathComponent("empty.mov")
            if mode == .display {
                await #expect(throws: VideoRecordingError.self) {
                    _ = try await recorder.record(mode: mode, display: 1, delay: 0, to: output)
                }
            } else {
                let result = try await recorder.record(mode: mode, display: 1, delay: 0, to: output)
                #expect(result == nil)
            }
            #expect(!recorder.isRunning)
        }
    }

    @Test func stopCancelsCountdownAndRefusesConcurrentRecording() async throws {
        try await withDirectory { directory in
            let recorder = VideoRecorder(executableURL: URL(fileURLWithPath: "/usr/bin/false"))
            let output = directory.appendingPathComponent("delayed.mov")
            let recording = Task { try await recorder.record(mode: .display, display: 1, delay: 30, to: output) }
            await Task.yield()
            #expect(recorder.isRunning)
            await #expect(throws: CaptureError.self) {
                _ = try await recorder.record(mode: .display, display: 1, delay: 0, to: output)
            }
            recorder.stop()
            let result = try await recording.value
            #expect(result == nil)
            #expect(!recorder.isRunning)
            #expect(!FileManager.default.fileExists(atPath: output.path))
        }
    }

    @Test(arguments: [false, true])
    func interruptionFinalizesAndPreservesMovie(cancelTask: Bool) async throws {
        try await withDirectory { directory in
            try await makeMovie(at: directory.appendingPathComponent("fixture.mov"))
            let executable = try script(in: directory, body: """
                trap 'trap "exit 42" INT; /bin/sleep 0.1; cp "$(dirname "$0")/fixture.mov" "$output"; exit 0' INT
                touch "$(dirname "$0")/ready"
                while :; do /bin/sleep 0.05; done
                """)
            let recorder = VideoRecorder(executableURL: executable)
            recorder.stop()
            let output = directory.appendingPathComponent("recording.mov")
            let recording = Task { try await recorder.record(mode: .display, display: 1, delay: 0, to: output) }
            let ready = directory.appendingPathComponent("ready")
            try await waitForFile(ready)
            if cancelTask { recording.cancel() } else { recorder.stop() }
            recorder.stop()
            let result = try await recording.value
            #expect(result == output)
            try await VideoRecorder.validate(output)
            #expect(!recorder.isRunning)
        }
    }

    @Test func stopBeforeSelectionAcceptsSIGINTWithoutMovie() async throws {
        try await withDirectory { directory in
            let executable = try script(in: directory, body: "touch \"$(dirname \"$0\")/ready\"\nexec /bin/sleep 30")
            let recorder = VideoRecorder(executableURL: executable)
            let output = directory.appendingPathComponent("cancelled.mov")
            let recording = Task { try await recorder.record(mode: .region, display: 1, delay: 0, to: output) }
            try await waitForFile(directory.appendingPathComponent("ready"))
            recorder.stop()
            let result = try await recording.value
            #expect(result == nil)
            #expect(!recorder.isRunning)
            #expect(!FileManager.default.fileExists(atPath: output.path))
        }
    }

    @Test func cancellationBeforeStartDoesNotLaunchProcess() async throws {
        try await withDirectory { directory in
            let recorder = VideoRecorder(executableURL: URL(fileURLWithPath: "/usr/bin/false"))
            let output = directory.appendingPathComponent("cancelled.mov")
            let recording = Task { try await recorder.record(mode: .display, display: 1, delay: 0, to: output) }
            recording.cancel()
            await #expect(throws: CancellationError.self) { try await recording.value }
            #expect(!recorder.isRunning)
            #expect(!FileManager.default.fileExists(atPath: output.path))
        }
    }

    @Test func launchFailureReleasesRecorder() async throws {
        try await withDirectory { directory in
            let recorder = VideoRecorder(executableURL: directory.appendingPathComponent("absent"))
            let output = directory.appendingPathComponent("failed.mov")
            await #expect(throws: CocoaError.self) {
                _ = try await recorder.record(mode: .display, display: 1, delay: 0, to: output)
            }
            #expect(!recorder.isRunning)
            #expect(!FileManager.default.fileExists(atPath: output.appendingPathExtension("stderr").path))
        }
    }

    @Test func refusesToOverwriteExistingMovie() async throws {
        try await withDirectory { directory in
            let output = directory.appendingPathComponent("existing.mov")
            let original = Data("preserved".utf8)
            try original.write(to: output)
            let recorder = VideoRecorder(executableURL: URL(fileURLWithPath: "/usr/bin/false"))
            await #expect(throws: CocoaError.self) {
                _ = try await recorder.record(mode: .display, display: 1, delay: 0, to: output)
            }
            #expect(try Data(contentsOf: output) == original)
            #expect(!recorder.isRunning)
        }
    }

    private func script(in directory: URL, body: String) throws -> URL {
        let script = directory.appendingPathComponent("capture.sh")
        try "#!/bin/sh\nfor output; do :; done\n\(body)\n".write(to: script, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: script.path)
        return script
    }

    private func waitForFile(_ file: URL) async throws {
        let deadline = ContinuousClock.now + .seconds(5)
        while !FileManager.default.fileExists(atPath: file.path), ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(FileManager.default.fileExists(atPath: file.path))
    }

    private func withDirectory(_ body: (URL) async throws -> Void) async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { do { try FileManager.default.removeItem(at: directory) } catch { Issue.record(error) } }
        try await body(directory)
    }

    private func makeMovie(at output: URL) async throws {
        let writer = try AVAssetWriter(outputURL: output, fileType: .mov)
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 64, AVVideoHeightKey: 64
        ])
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
            kCVPixelBufferWidthKey as String: 64, kCVPixelBufferHeightKey as String: 64
        ])
        writer.add(input)
        #expect(writer.startWriting())
        writer.startSession(atSourceTime: .zero)
        var buffer: CVPixelBuffer?
        let bufferStatus = CVPixelBufferCreate(kCFAllocatorDefault, 64, 64, kCVPixelFormatType_32ARGB, nil, &buffer)
        #expect(bufferStatus == kCVReturnSuccess)
        let pixels = try #require(buffer)
        CVPixelBufferLockBaseAddress(pixels, [])
        memset(CVPixelBufferGetBaseAddress(pixels), 0, CVPixelBufferGetDataSize(pixels))
        CVPixelBufferUnlockBaseAddress(pixels, [])
        for frame in 0..<3 {
            let deadline = ContinuousClock.now + .seconds(5)
            while !input.isReadyForMoreMediaData, ContinuousClock.now < deadline {
                try await Task.sleep(for: .milliseconds(10))
            }
            #expect(adaptor.append(pixels, withPresentationTime: CMTime(value: Int64(frame), timescale: 10)))
        }
        input.markAsFinished()
        await writer.finishWriting()
        #expect(writer.status == .completed)
    }
}
