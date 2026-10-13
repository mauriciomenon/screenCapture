import AppKit
import Foundation
import Testing
@testable import ScreenCapture

struct AppLanguageTests {
    @Test
    func translationsHaveMatchingKeysAndFormats() throws {
        let placeholders = try NSRegularExpression(pattern: #"%%|%(?:\d+\$)?(?:ld|d|@)"#)
        let tables = try AppLanguage.allCases.map { language in
            let url = try #require(language.bundle.url(forResource: "Localizable", withExtension: "strings"))
            let data = try Data(contentsOf: url)
            let strings = try #require(
                PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: String]
            )
            let formats = strings.mapValues { text in
                placeholders.matches(in: text, range: NSRange(text.startIndex..., in: text))
                    .map { (text as NSString).substring(with: $0.range) }
                    .filter { $0 != "%%" }
            }
            return (language: language, strings: strings, formats: formats)
        }
        let reference = try #require(tables.first)
        #expect(!reference.strings.isEmpty)
        for table in tables {
            #expect(Set(table.strings.keys) == Set(reference.strings.keys), "\(table.language.rawValue)")
            for (key, text) in table.strings {
                #expect(!key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                #expect(!text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                        "\(table.language.rawValue): \(key)")
                #expect(table.formats[key] == reference.formats[key], "\(table.language.rawValue): \(key)")
            }
        }
    }

    @Test
    func switchesLanguageInTheSameProcess() {
        let choices: [(AppLanguage, (settings: String, quit: String))] = [
            (.portuguese, ("Ajustes", "Sair")),
            (.english, ("Settings", "Quit")),
            (.spanish, ("Configuraci\u{00F3}n", "Salir")),
            (.english, ("Settings", "Quit")),
            (.portuguese, ("Ajustes", "Sair"))
        ]
        for (language, labels) in choices {
            #expect(language.text("menu.settings") == labels.settings)
            #expect(language.text("menu.quit") == labels.quit)
            let region = language.text("mode.region")
            #expect(!region.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            #expect(region != "mode.region")
        }
    }

    @Test(arguments: AppLanguage.allCases)
    func preservesMessageArguments(language: AppLanguage) {
        let detail = "Falha de teste: 100% %@ %d"
        let message = language.text("error.copy", detail)
        #expect(message.contains(detail))
        #expect(message != "error.copy")

        let delayed = language.text("status.delayed", 37)
        #expect(delayed.contains("37"))
        #expect(!delayed.contains("%"))
        #expect(delayed != "status.delayed")
    }

    @Test(arguments: AppLanguage.allCases)
    @MainActor
    func creditsPreserveAuthorAndClickableRepositoryLinks(language: AppLanguage) throws {
        let url = try #require(language.bundle.url(forResource: "Credits", withExtension: "rtf"))
        let credits = try NSAttributedString(
            url: url, options: [.documentType: NSAttributedString.DocumentType.rtf], documentAttributes: nil
        )
        #expect(credits.string.contains("Mauricio Menon"))
        let expectedLinks = [
            "github.com/mauriciomenon/screenCapture": "https://github.com/mauriciomenon/screenCapture",
            "gitlab.com/mauricio.menon/screenCapture": "https://gitlab.com/mauricio.menon/screenCapture"
        ]
        var links: [String: String] = [:]
        credits.enumerateAttribute(.link, in: NSRange(location: 0, length: credits.length)) { value, range, _ in
            guard let url = value as? URL else { return }
            links[(credits.string as NSString).substring(with: range)] = url.absoluteString
        }
        #expect(links == expectedLinks)
        for label in expectedLinks.keys {
            #expect(credits.string.contains(label))
        }
    }
}
