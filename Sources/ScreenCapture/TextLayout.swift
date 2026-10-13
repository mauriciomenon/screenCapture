import Foundation

nonisolated enum TextLayout {
    struct Line: Sendable {
        let text: String
        let bounds: CGRect
    }

    static func format(_ lines: [Line]) -> String {
        var blocks: [String] = []
        var previous: Line?
        var blockIsList = false
        for line in lines {
            let text = line.text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            guard !text.isEmpty else { continue }
            let listItem = text.hasPrefix("- ") || text.hasPrefix("* ") || text.hasPrefix("\u{2022} ")
                || text.range(of: #"^\d+[.)] "#, options: .regularExpression) != nil
            var adjacent = false
            if let previous {
                let height = max(previous.bounds.height, line.bounds.height)
                let gap = previous.bounds.minY - line.bounds.maxY
                adjacent = gap >= -height * 0.25 && gap <= height
                    && abs(previous.bounds.minX - line.bounds.minX) <= height * 1.5
            }
            if adjacent && !listItem {
                blocks[blocks.count - 1] += " \(text)"
            } else if adjacent && listItem && blockIsList {
                blocks[blocks.count - 1] += "\n\(text)"
            } else {
                blocks.append(text)
                blockIsList = listItem
            }
            previous = line
        }
        return blocks.map { block in
            block.components(separatedBy: "\n").map(wrapped).joined(separator: "\n")
        }.joined(separator: "\n\n")
    }

    private static func wrapped(_ text: String) -> String {
        var output: [String] = []
        var line = ""
        for word in text.split(separator: " ") {
            var remaining = word
            while remaining.count > 100 {
                if !line.isEmpty {
                    output.append(line)
                    line = ""
                }
                output.append(String(remaining.prefix(100)))
                remaining = remaining.dropFirst(100)
            }
            if line.isEmpty {
                line = String(remaining)
            } else if line.count + remaining.count + 1 <= 100 {
                line += " \(remaining)"
            } else {
                output.append(line)
                line = String(remaining)
            }
        }
        if !line.isEmpty { output.append(line) }
        return output.joined(separator: "\n")
    }
}
