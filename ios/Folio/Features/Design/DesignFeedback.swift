import Foundation

/// The feedback email (Batch P): which design the person prefers, their words, and how many
/// days they spent in each — shown to them in Mail before anything is sent. No analytics.
enum DesignFeedback {
    static let address = "support@devilsense.com"

    static func body(preferred: AppDesign, note: String, counts: [AppDesign: Int], version: String) -> String {
        var lines = [
            String(localized: "My favourite design: \(preferred.name)"),
            "",
            note.trimmingCharacters(in: .whitespacesAndNewlines),
            "",
            String(localized: "Days used — Classic: \(counts[.classic] ?? 0), Daylight: \(counts[.daylight] ?? 0), Atlas: \(counts[.atlas] ?? 0)"),
            String(localized: "Folio \(version)"),
        ]
        if lines[2].isEmpty { lines.remove(at: 2) }
        return lines.joined(separator: "\n")
    }

    static func mailURL(preferred: AppDesign, note: String, counts: [AppDesign: Int], version: String) -> URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = address
        components.queryItems = [
            URLQueryItem(name: "subject", value: String(localized: "Folio design feedback: \(preferred.name)")),
            URLQueryItem(name: "body", value: body(preferred: preferred, note: note, counts: counts, version: version)),
        ]
        return components.url
    }

    static var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(version) (\(build))"
    }
}
