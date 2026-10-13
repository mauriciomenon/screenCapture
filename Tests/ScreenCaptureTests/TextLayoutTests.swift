import Foundation
import Testing
@testable import ScreenCapture

struct TextLayoutTests {
    @Test
    func joinsNearbyLinesAndCleansWhitespace() {
        let lines = [
            TextLayout.Line(text: "  Texto\tcom espacos  ", bounds: CGRect(x: 0.1, y: 0.8, width: 0.6, height: 0.03)),
            TextLayout.Line(text: " continua aqui. ", bounds: CGRect(x: 0.1, y: 0.76, width: 0.5, height: 0.03))
        ]
        #expect(TextLayout.format(lines) == "Texto com espacos continua aqui.")
    }

    @Test
    func preservesParagraphsAndLists() {
        let lines = [
            TextLayout.Line(text: "Primeiro paragrafo.", bounds: CGRect(x: 0.1, y: 0.85, width: 0.6, height: 0.03)),
            TextLayout.Line(text: "- Primeiro item", bounds: CGRect(x: 0.1, y: 0.73, width: 0.4, height: 0.03)),
            TextLayout.Line(text: "com continuacao", bounds: CGRect(x: 0.12, y: 0.69, width: 0.5, height: 0.03)),
            TextLayout.Line(text: "- Segundo item", bounds: CGRect(x: 0.1, y: 0.65, width: 0.4, height: 0.03)),
            TextLayout.Line(text: "Outro paragrafo.", bounds: CGRect(x: 0.1, y: 0.5, width: 0.5, height: 0.03))
        ]
        #expect(TextLayout.format(lines) ==
            "Primeiro paragrafo.\n\n- Primeiro item com continuacao\n- Segundo item\n\nOutro paragrafo.")
    }

    @Test
    func separatesColumnsAndNumberedItems() {
        let lines = [
            TextLayout.Line(text: "Coluna esquerda", bounds: CGRect(x: 0.1, y: 0.8, width: 0.3, height: 0.03)),
            TextLayout.Line(text: "Coluna direita", bounds: CGRect(x: 0.6, y: 0.76, width: 0.3, height: 0.03)),
            TextLayout.Line(text: "1. Um", bounds: CGRect(x: 0.6, y: 0.6, width: 0.3, height: 0.03)),
            TextLayout.Line(text: "2. Dois", bounds: CGRect(x: 0.6, y: 0.56, width: 0.3, height: 0.03))
        ]
        #expect(TextLayout.format(lines) == "Coluna esquerda\n\nColuna direita\n\n1. Um\n2. Dois")
    }

    @Test
    func wrapsWordsWithoutLosingContent() {
        let words = Array(repeating: "palavra", count: 50).joined(separator: " ")
        let result = TextLayout.format([
            TextLayout.Line(text: words, bounds: CGRect(x: 0.1, y: 0.8, width: 0.8, height: 0.03))
        ])
        #expect(result.split(separator: "\n").allSatisfy { $0.count <= 100 })
        #expect(result.replacingOccurrences(of: "\n", with: " ") == words)
    }

    @Test
    func handlesLongTokensAndEmptyLines() {
        let token = String(repeating: "a", count: 230)
        let result = TextLayout.format([
            TextLayout.Line(text: "  \n\t  ", bounds: .zero),
            TextLayout.Line(text: token, bounds: CGRect(x: 0.1, y: 0.8, width: 0.8, height: 0.03)),
            TextLayout.Line(text: "", bounds: .zero)
        ])
        #expect(result.split(separator: "\n").allSatisfy { $0.count <= 100 })
        #expect(result.replacingOccurrences(of: "\n", with: "") == token)
        #expect(TextLayout.format([]).isEmpty)
    }
}
