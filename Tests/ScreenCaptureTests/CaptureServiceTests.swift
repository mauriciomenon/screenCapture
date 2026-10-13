import Foundation
import Testing
@testable import ScreenCapture

@Suite(.serialized)
@MainActor
struct CaptureServiceTests {
    @Test func reportsProcessFailure() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { do { try FileManager.default.removeItem(at: directory) } catch { Issue.record(error) } }
        let service = CaptureService(executableURL: URL(fileURLWithPath: "/usr/bin/false"))
        do {
            try await service.capture(mode: .display, display: 1, delay: 0,
                                      to: directory.appendingPathComponent("image.png"))
            Issue.record("O processo que falhou foi aceito.")
        } catch CaptureError.failed(let status, _) {
            #expect(status == 1)
        }
        #expect(!service.isRunning)
    }

    @Test(arguments: [false, true])
    func cancellationStopsProcessAndReleasesService(cancelTask: Bool) async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { do { try FileManager.default.removeItem(at: directory) } catch { Issue.record(error) } }
        let script = directory.appendingPathComponent("wait.sh")
        try "#!/bin/sh\nexec /bin/sleep 30\n".write(to: script, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: script.path)
        let service = CaptureService(executableURL: script)
        let task = Task {
            try await service.capture(mode: .display, display: 1, delay: 0,
                                      to: directory.appendingPathComponent("image.png"))
        }
        try await Task.sleep(for: .milliseconds(100))
        #expect(service.isRunning)
        if cancelTask { task.cancel() } else { service.cancel() }
        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(!service.isRunning)
    }

    @Test func refusesConcurrentCaptures() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { do { try FileManager.default.removeItem(at: directory) } catch { Issue.record(error) } }
        let script = directory.appendingPathComponent("wait.sh")
        try "#!/bin/sh\nexec /bin/sleep 30\n".write(to: script, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: script.path)
        let service = CaptureService(executableURL: script)
        let task = Task {
            try await service.capture(mode: .display, display: 1, delay: 0,
                                      to: directory.appendingPathComponent("first.png"))
        }
        try await Task.sleep(for: .milliseconds(100))
        do {
            try await service.capture(mode: .display, display: 1, delay: 0,
                                      to: directory.appendingPathComponent("second.png"))
            Issue.record("Uma captura concorrente foi aceita.")
        } catch CaptureError.busy {
            #expect(service.isRunning)
        }
        service.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
    }
}
