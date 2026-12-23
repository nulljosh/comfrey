import SwiftUI

struct SessionHistoryView: View {
    @Environment(BodyworkSessionStore.self) private var store

    var body: some View {
        // Pushed from Body, which owns the navigation stack.
        Group {
            if store.sessions.isEmpty {
                EmptyState(title: "No Sessions", message: "Open a map or a point in Body to log your first session.")
            } else {
                List {
                    ForEach(store.sessions) { session in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(session.type.uppercased())
                                    .font(.caption2)
                                    .fontWeight(.semibold)
                                    .tracking(1)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(session.date, style: .date)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(session.name)
                                .fontWeight(.medium)
                            Text(session.area)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                    .onDelete { offsets in
                        store.delete(at: offsets)
                    }
                }
            }
        }
        .navigationTitle("Session Log")
    }
}
