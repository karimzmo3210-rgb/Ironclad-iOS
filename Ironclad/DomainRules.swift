import Foundation

enum DomainRules {
    static let maximumCount = 50

    /// Accept an ASCII domain only, not a path, scheme, wildcard, port or IP address.
    /// Add alternate hosts explicitly if needed; actual filtering is performed by iOS.
    static func normalized(_ input: String) -> String? {
        let candidate = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard candidate.utf8.count <= 253 else { return nil }
        let labels = candidate.split(separator: ".", omittingEmptySubsequences: false)
        guard labels.count >= 2 else { return nil }
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789-")
        for label in labels {
            guard (1...63).contains(label.utf8.count),
                  !label.hasPrefix("-"), !label.hasSuffix("-"),
                  label.unicodeScalars.allSatisfy({ allowed.contains($0) }) else { return nil }
        }
        guard let last = labels.last, last.contains(where: { $0.isLetter }) else { return nil }
        return candidate
    }
}
