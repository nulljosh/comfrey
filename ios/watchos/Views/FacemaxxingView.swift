import SwiftUI

struct MaxxingView: View {
    let track: MaxxingTrack
    // Same key as the old Facemaxxing list, so ticks already saved there stay.
    @AppStorage("facemaxxing.checked") private var checkedRaw: String = "{}"

    private var todayKey: String {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f.string(from: Date())
    }

    private var checked: [String: [String: Bool]] {
        guard let data = checkedRaw.data(using: .utf8),
              let dict = try? JSONDecoder().decode([String: [String: Bool]].self, from: data)
        else { return [:] }
        return dict
    }

    private var todayChecks: [String: Bool] { checked[todayKey] ?? [:] }
    private var completedToday: Int { track.habits.filter { todayChecks[$0.id] == true }.count }
    private var areas: [String] {
        track.habits.reduce(into: []) { if !$0.contains($1.area) { $0.append($1.area) } }
    }

    var body: some View {
        List {
            Section {
                HStack {
                    Text("Done today").font(.caption2).foregroundStyle(.secondary)
                    Spacer()
                    Text("\(completedToday)")
                        .font(.headline).foregroundStyle(.tint)
                }
            }
            ForEach(areas, id: \.self) { area in
                Section(area) {
                    ForEach(track.habits.filter { $0.area == area }) { h in
                        row(h)
                    }
                }
            }
        }
        .navigationTitle(track.title)
    }

    private func row(_ h: MaxxingHabit) -> some View {
        Button {
            toggle(h.id)
        } label: {
            HStack {
                Image(systemName: todayChecks[h.id] == true ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(todayChecks[h.id] == true ? .green : .secondary)
                VStack(alignment: .leading, spacing: 1) {
                    Text(h.title).font(.caption)
                    Text(h.evidence.rawValue).font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func toggle(_ id: String) {
        var dict = checked
        var today = dict[todayKey] ?? [:]
        today[id] = !(today[id] ?? false)
        dict[todayKey] = today
        if let data = try? JSONEncoder().encode(dict),
           let str = String(data: data, encoding: .utf8) {
            checkedRaw = str
        }
    }
}
