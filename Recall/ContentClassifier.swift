import Foundation

// Lightweight, display-time classification of a text item into Code / Markdown.
// These are heuristics, not parsers: they decide how a card is *presented*; the
// stored content and paste-back are always the raw text. URL classification
// lives in `detectURL(in:)`.

/// True when the text looks like source code (keywords, braces, indentation).
func looksLikeCode(_ text: String?) -> Bool {
    guard let text, text.count > 30 else { return false }
    var score = 0
    let keywords = ["func ", "var ", "let ", "const ", "def ", "class ", "import ",
                    "struct ", "enum ", "#include", "return ", "->", "=>", ":=", "fn "]
    for kw in keywords where text.contains(kw) { score += 1 }
    if text.contains("{") && text.contains("}") { score += 1 }
    let lines = text.components(separatedBy: "\n")
    let indented = lines.dropFirst().filter { $0.hasPrefix("  ") || $0.hasPrefix("\t") }
    if lines.count > 2 && indented.count >= 2 { score += 1 }
    return score >= 2
}

/// True when the text looks like Markdown prose (headings, lists, links, fences,
/// emphasis, blockquotes). Requires at least two distinct signals so a stray
/// bullet or asterisk in plain text doesn't trip it.
func looksLikeMarkdown(_ text: String?) -> Bool {
    guard let text, text.count > 20 else { return false }
    let lines = text.components(separatedBy: "\n")
    var score = 0

    // ATX headings: up to six leading '#' followed by a space.
    if lines.contains(where: isMarkdownHeading) { score += 1 }

    // Two or more list items (bulleted or numbered).
    if lines.filter(isMarkdownListItem).count >= 2 { score += 1 }

    // Fenced code block.
    if text.contains("```") { score += 1 }

    // Inline link or image: the `](` bridge is a strong, cheap signal.
    if text.contains("](") { score += 1 }

    // Bold / emphasis.
    if text.contains("**") { score += 1 }

    // Blockquote line.
    if lines.contains(where: { $0.hasPrefix("> ") }) { score += 1 }

    return score >= 2
}

private func isMarkdownHeading(_ line: String) -> Bool {
    let trimmed = line.drop(while: { $0 == " " })
    var hashes = 0
    for ch in trimmed {
        if ch == "#" { hashes += 1 } else { break }
    }
    guard hashes >= 1, hashes <= 6 else { return false }
    let rest = trimmed.dropFirst(hashes)
    return rest.first == " "
}

private func isMarkdownListItem(_ line: String) -> Bool {
    let trimmed = line.drop(while: { $0 == " " })
    if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") || trimmed.hasPrefix("+ ") {
        return true
    }
    // Ordered list: one or more digits, then ". " or ") ".
    var digits = 0
    var iter = trimmed.makeIterator()
    var current = iter.next()
    while let ch = current, ch.isNumber { digits += 1; current = iter.next() }
    guard digits >= 1 else { return false }
    let afterDigits = trimmed.dropFirst(digits)
    return afterDigits.hasPrefix(". ") || afterDigits.hasPrefix(") ")
}
