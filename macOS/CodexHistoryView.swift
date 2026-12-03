import SwiftUI

struct CodexHistoryView: View {
    let executable: String
    let folder: String
    let onSelect: (CodexConnection.Session) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var sessions: [CodexConnection.Session] = []
    @State private var search = ""
    @State private var allFolders = false
    @State private var choseScope = false
    @State private var revision = 0
    @State private var loading = true
    @State private var failure = false

    private var matches: [CodexConnection.Session] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let workspace = SavedSession.workspace(folder)
        return sessions.filter { session in
            (allFolders || folder.isEmpty || SavedSession.workspace(session.cwd) == workspace)
                && (query.isEmpty || session.title.localizedCaseInsensitiveContains(query)
                    || session.preview.localizedCaseInsensitiveContains(query)
                    || session.cwd.localizedCaseInsensitiveContains(query))
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(tr("Переписки Codex", "Codex conversations")).font(.headline)
            HStack {
                TextField(tr("Поиск по названию, тексту или папке", "Search titles, previews, or folders"), text: $search)
                Button { revision += 1 } label: {
                    Label(tr("Обновить", "Refresh"), systemImage: "arrow.clockwise")
                }.disabled(loading)
            }
            if !folder.isEmpty {
                Toggle(tr("Все папки", "All folders"), isOn: Binding(get: { allFolders }, set: {
                    allFolders = $0
                    choseScope = true
                }))
            }
            if matches.isEmpty {
                Text(loading ? tr("Загружаю переписки…", "Loading conversations…")
                    : failure ? tr("Не удалось загрузить переписки из Codex CLI.", "Could not load conversations from Codex CLI.")
                    : tr("Переписки не найдены.", "No conversations found."))
                    .foregroundStyle(.secondary).frame(maxHeight: .infinity)
            } else {
                List(matches) { session in
                    let available = (try? URL(fileURLWithPath: session.cwd).resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
                    Button { onSelect(session); dismiss() } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(session.title).lineLimit(2)
                            HStack {
                                Text((session.cwd as NSString).abbreviatingWithTildeInPath)
                                    .truncationMode(.middle).lineLimit(1)
                                Spacer()
                                Text(Date(timeIntervalSince1970: session.updatedAt), style: .relative)
                            }.font(.caption).foregroundStyle(.secondary)
                            if !available {
                                Text(tr("Папка недоступна", "Folder unavailable")).font(.caption).foregroundStyle(.secondary)
                            }
                        }.padding(.vertical, 3).frame(maxWidth: .infinity, alignment: .leading)
                    }.buttonStyle(.plain).disabled(!available)
                }
                if failure {
                    Text(tr("Не удалось обновить список.", "Could not refresh the list.")).font(.caption).foregroundStyle(.secondary)
                }
            }
            HStack {
                Spacer()
                Button(tr("Закрыть", "Close")) { dismiss() }.keyboardShortcut(.cancelAction)
            }
        }
        .padding(20).frame(width: 620, height: 480)
        .task(id: revision) {
            loading = true
            do {
                let path = executable
                let loaded = try await Task.detached { try CodexConnection.sessions(executable: path) }.value
                guard !Task.isCancelled else { return }
                sessions = loaded
                if !choseScope, !folder.isEmpty, !loaded.isEmpty {
                    let workspace = SavedSession.workspace(folder)
                    allFolders = !loaded.contains { SavedSession.workspace($0.cwd) == workspace }
                }
                failure = false
            } catch {
                guard !Task.isCancelled else { return }
                failure = true
            }
            loading = false
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            if !loading { revision += 1 }
        }
    }
}
