import Combine
import Foundation

struct HistoryEntry: Codable, Equatable, Identifiable {
    let id: UUID
    let timestamp: Date
    let engine: String
    let model: String
    let folder: String
    let sessionID: String?
    let prompt: String
    let thinking: String
    let response: String
    let status: String
    let duration: Int?
    var imagePath: String? = nil

    var isImage: Bool { imagePath != nil }
}

@MainActor
final class HistoryStore: ObservableObject {
    static let shared = HistoryStore(fileURL: FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/PoruBot/history.json"))

    @Published private(set) var entries: [HistoryEntry] = []
    @Published private(set) var error: String?
    private let fileURL: URL
    private var readable = true
    private let limit = 150

    init(fileURL: URL) {
        self.fileURL = fileURL
        do {
            let data = try Data(contentsOf: fileURL)
            entries = Array(try JSONDecoder().decode([HistoryEntry].self, from: data).prefix(limit))
        } catch let error as NSError where error.domain == NSCocoaErrorDomain && error.code == NSFileReadNoSuchFileError {
            // The first completed run creates the history.
        } catch {
            readable = false
            self.error = tr("Не удалось прочитать history.json.", "Could not read history.json.")
        }
    }

    func insert(_ entry: HistoryEntry) {
        save(Array(([entry] + entries.filter { $0.id != entry.id }).prefix(limit)))
    }

    func delete(_ id: UUID) { save(entries.filter { $0.id != id }) }
    func clear() { save([]) }

    private func save(_ updated: [HistoryEntry]) {
        guard readable else { return }
        let files = FileManager.default
        let folder = fileURL.deletingLastPathComponent()
        // Stage private data on the same volume before atomically replacing the previous history.
        let staging = folder.appendingPathComponent(".history-\(UUID().uuidString)", isDirectory: true)
        do {
            try files.createDirectory(at: folder, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
            try files.createDirectory(at: staging, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
            defer { try? files.removeItem(at: staging) }
            let next = staging.appendingPathComponent("history.json")
            try JSONEncoder().encode(updated).write(to: next, options: .withoutOverwriting)
            try files.setAttributes([.posixPermissions: 0o600], ofItemAtPath: next.path)
            guard rename(next.path, fileURL.path) == 0 else {
                throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
            }
            entries = updated
            error = nil
        } catch {
            self.error = tr("Не удалось сохранить историю.", "Could not save conversation history.")
        }
    }
}
