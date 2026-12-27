import SwiftUI

/// Looksmaxxing or Lifemaxxing: up to five picked habits to tick each day, then every habit to choose from.
struct MaxxingView: View {
    let track: MaxxingTrack
    // Same keys as the Mac app. Ticks already saved by the old Facemaxxing screen stay.
    @AppStorage("facemaxxing.checked") private var checkedRaw: String = "{}"
    @AppStorage private var planRaw: String

    init(track: MaxxingTrack) {
        self.track = track
        _planRaw = AppStorage(wrappedValue: track.starter.joined(separator: ","), "maxxing.plan.\(track.rawValue)")
    }

    private var todayKey: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }

    private var checked: [String: [String: Bool]] {
        guard let data = checkedRaw.data(using: .utf8),
              let dict = try? JSONDecoder().decode([String: [String: Bool]].self, from: data)
        else { return [:] }
        return dict
    }

    private var todayChecks: [String: Bool] { checked[todayKey] ?? [:] }
    private var plan: [String] { planRaw.split(separator: ",").map(String.init) }
    private var picked: [MaxxingHabit] { plan.compactMap { id in track.habits.first { $0.id == id } } }
    private var completedToday: Int { picked.filter { todayChecks[$0.id] == true }.count }

    var body: some View {
        List {
            todaySection
            if track == .looks { faceScanSection }
            habitsSection
            skipSection
        }
        .navigationTitle(track.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var todaySection: some View {
        Section {
            HStack {
                Text("Today")
                Spacer()
                Text("\(completedToday) of \(picked.count)")
                    .foregroundStyle(.tint)
                    .bold()
            }
            if picked.isEmpty {
                Text("Nothing picked yet. Choose one or two habits to start.")
                    .foregroundStyle(.secondary)
            }
            ForEach(picked) { h in
                tickRow(h)
            }
        } header: {
            Text(track.intro).textCase(nil)
        }
    }

    // The scan itself is not in the app yet, so this opens the web one.
    private var faceScanSection: some View {
        Section {
            Link(destination: URL(string: "https://comfrey.jaybulb.com/#/face-scan")!) {
                Label("Face scan on the web", systemImage: "face.dashed")
            }
        } footer: {
            Text("Opens in your browser, where you may need to sign in.")
        }
    }

    private func tickRow(_ h: MaxxingHabit) -> some View {
        let isChecked = todayChecks[h.id] == true
        return Button {
            toggle(h.id)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isChecked ? Color.accentColor : .secondary)
                Text(h.title)
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isChecked ? "Done today, \(h.title)" : "Mark done today, \(h.title)")
    }

    // Every habit stays listed, picked or not, so picking one never removes the row its page was opened from.
    private var habitsSection: some View {
        Section("Habits") {
            ForEach(track.habits) { h in
                NavigationLink {
                    MaxxingHabitView(habit: h, planRaw: $planRaw)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(h.title)
                            Text(h.area)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if plan.contains(h.id) {
                            Text("Picked")
                                .font(.caption)
                                .foregroundStyle(.tint)
                        }
                    }
                }
            }
        }
    }

    private var skipSection: some View {
        Section {
            ForEach(track.skip, id: \.self) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.what)
                    Text(item.why)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        } header: {
            Text("Skip these")
        } footer: {
            Text("General information, not medical advice.")
        }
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

private struct MaxxingHabitView: View {
    let habit: MaxxingHabit
    @Binding var planRaw: String

    private var plan: [String] { planRaw.split(separator: ",").map(String.init) }

    var body: some View {
        List {
            Section {
                Text(habit.summary)
                Label(habit.effort, systemImage: "clock")
                Label(habit.evidence.rawValue, systemImage: "book")
            }
            Section("Steps") {
                ForEach(Array(habit.steps.enumerated()), id: \.offset) { i, s in
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(i + 1).")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                        Text(s)
                    }
                }
            }
            Section {
                Text(habit.note).foregroundStyle(.secondary)
            }
            Section {
                pickButton
            } footer: {
                Text("General information, not medical advice.")
            }
        }
        .navigationTitle(habit.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var pickButton: some View {
        let isPicked = plan.contains(habit.id)
        let isFull = plan.count >= MaxxingTrack.maxPlan
        return Button(isPicked ? "Remove from my day"
                      : isFull ? "You have \(MaxxingTrack.maxPlan). Remove one first" : "Add to my day") {
            let next = isPicked ? plan.filter { $0 != habit.id } : plan + [habit.id]
            planRaw = next.joined(separator: ",")
        }
        .disabled(!isPicked && isFull)
    }
}
