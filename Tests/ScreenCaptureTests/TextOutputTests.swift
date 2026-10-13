import Foundation
import Testing
@testable import ScreenCapture

struct TextOutputTests {
    @Test func savesUTF8AlongsideOriginalWithoutChangingImage() async throws {
        let directory = try makeDirectory()
        defer { do { try FileManager.default.removeItem(at: directory) } catch { Issue.record(error) } }
        let image = directory.appendingPathComponent("Captura.png")
        let original = Data([1, 2, 3])
        try original.write(to: image)
        let text = "Portugues: a\u{00e7}\u{00e3}o. Espanhol: ni\u{00f1}o. English: hello.\n\nOutro paragrafo."
        let destination = try await TextOutput.save(text, alongside: image)
        #expect(destination.lastPathComponent == "Captura.txt")
        #expect(try String(contentsOf: destination, encoding: .utf8) == text)
        #expect(try Data(contentsOf: image) == original)
    }

    @Test func refusesToOverwriteExistingText() async throws {
        let directory = try makeDirectory()
        defer { do { try FileManager.default.removeItem(at: directory) } catch { Issue.record(error) } }
        let image = directory.appendingPathComponent("Captura.png")
        let destination = try await TextOutput.save("Original", alongside: image)
        await #expect(throws: (any Error).self) {
            try await TextOutput.save("Substituto", alongside: image)
        }
        #expect(try String(contentsOf: destination, encoding: .utf8) == "Original")
    }

    @Test func emptyRecognitionDoesNotCreateTextFile() async throws {
        let directory = try makeDirectory()
        defer { do { try FileManager.default.removeItem(at: directory) } catch { Issue.record(error) } }
        let image = directory.appendingPathComponent("Captura.png")
        await #expect(throws: (any Error).self) {
            try await TextOutput.save(" \n\t", alongside: image)
        }
        #expect(try FileManager.default.contentsOfDirectory(atPath: directory.path).isEmpty)
    }

    private func makeDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        return directory
    }
}
