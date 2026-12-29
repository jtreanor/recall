import Foundation

/// Returns the URL only when the entire clipboard text *is* a single URL —
/// e.g. a link copied from the address bar. Text that merely *contains* a link
/// (a sentence, a large markdown block, a code snippet) is deliberately not
/// treated as a URL so it keeps its natural Text/Code/Markdown classification.
func detectURL(in text: String) -> URL? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    // A real URL is a single whitespace-free token; bail early on anything with
    // internal spaces or newlines (prose, markdown, code).
    guard !trimmed.isEmpty, !trimmed.contains(where: { $0.isWhitespace }) else { return nil }
    guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return nil }
    let range = NSRange(trimmed.startIndex..., in: trimmed)
    // Require the link match to span the whole token — rejects things like
    // "label=https://x.com" where only part of the token is a link.
    guard let match = detector.firstMatch(in: trimmed, options: [], range: range),
          match.range == range else { return nil }
    return match.url
}
