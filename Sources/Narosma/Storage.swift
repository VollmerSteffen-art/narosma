// Storage.swift
// Keeps the user's answers and ticked steps in one JSON file:
// ~/Library/Application Support/Narosma/stand.json
// Nothing ever leaves the Mac.

import Foundation

enum Storage {
    static var fileURL: URL {
        // The self-test (scripts/selftest.sh) uses its own folder and never touches real data.
        if let test = ProcessInfo.processInfo.environment["NAROSMA_SELFTEST"] {
            return URL(fileURLWithPath: test, isDirectory: true).appendingPathComponent("stand.json")
        }
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Narosma", isDirectory: true)
                   .appendingPathComponent("stand.json")
    }

    /// Returns the saved state as a JSON text, or "null" if there is none or it is unreadable.
    static func load() -> String {
        guard let data = try? Data(contentsOf: fileURL),
              (try? JSONSerialization.jsonObject(with: data)) != nil,
              let text = String(data: data, encoding: .utf8) else { return "null" }
        return text
    }

    /// Saves the state. Only valid JSON is written, so a broken message can never destroy old data.
    static func save(_ json: String) {
        guard let data = json.data(using: .utf8),
              (try? JSONSerialization.jsonObject(with: data)) != nil else { return }
        let folder = fileURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? data.write(to: fileURL, options: .atomic)
    }
}
