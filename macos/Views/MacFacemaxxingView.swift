import SwiftUI

/// Looksmaxxing or Lifemaxxing: up to five picked habits to tick each day, then the rest to choose from.
struct MacMaxxingView: View {
    private static let skipTag = "skip-these"

    let track: MaxxingTrack
    @State private var selection: String?
    // Same key as the old Facemaxxing screen, so ticks already saved there stay.
    @AppStorage("facemaxxing.checked") private var checkedRaw: String = "{}"
    @AppStorage private var planRaw: String

    init(track: MaxxingTrack) {
        self.track = track
        _selection = State(initialValue: track.starter.first)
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
    private var others: [MaxxingHabit] { track.habits.filter { !plan.contains($0.id) } }
    private var completedToday: Int { picked.filter { todayChecks[$0.id] == true }.count }

    var body: some View {
        NavigationSplitView {
            sidebarList
                .navigationSplitViewColumnWidth(min: 220, ideal: 260)
        } detail: {
            detailPane
        }
    }

    private var sidebarList: some View {
        List(selection: $selection) {
            todaySection
            if track == .looks { faceScanSection }
            Section("More habits") {
                ForEach(others) { h in
                    habitLabel(h).tag(h.id)
                }
            }
            Section {
                Label("Skip these", systemImage: "hand.raised").tag(Self.skipTag)
            }
        }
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
                pickedRow(h).tag(h.id)
            }
        } header: {
            Text(track.intro)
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

    private func pickedRow(_ h: MaxxingHabit) -> some View {
        HStack {
            let isChecked = todayChecks[h.id] == true
            Button {
                toggle(h.id)
            } label: {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isChecked ? Color.accentColor : .secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isChecked ? "Done today, \(h.title)" : "Mark done today, \(h.title)")

            habitLabel(h)
        }
    }

    private func habitLabel(_ h: MaxxingHabit) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(h.title)
            Text(h.area)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var detailPane: some View {
        if selection == Self.skipTag {
            detailScroll { skipBlock }
        } else if let h = track.habits.first(where: { $0.id == selection }) {
            detailScroll {
                detailHeader(h)
                pickButton(h)
                Divider()
                stepsBlock(h)
                Divider()
                Text(h.note).foregroundStyle(.secondary)
            }
        } else {
            Text("Choose a habit")
                .foregroundStyle(.secondary)
        }
    }

    private func detailScroll<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                content()
                Text("General information, not medical advice.")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
    }

    private func detailHeader(_ h: MaxxingHabit) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(h.title).font(.largeTitle.bold())
            Text(h.summary)
                .font(.title3)
                .foregroundStyle(.secondary)
            HStack {
                Label(h.area, systemImage: "tag")
                Label(h.effort, systemImage: "clock")
                Label(h.evidence.rawValue, systemImage: "book")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    private func pickButton(_ h: MaxxingHabit) -> some View {
        let isPicked = plan.contains(h.id)
        let isFull = picked.count >= MaxxingTrack.maxPlan
        return Button(isPicked ? "Remove from my day"
                      : isFull ? "You have \(MaxxingTrack.maxPlan). Remove one first" : "Add to my day") {
            let next = isPicked ? plan.filter { $0 != h.id } : plan + [h.id]
            planRaw = next.joined(separator: ",")
        }
        .disabled(!isPicked && isFull)
    }

    private func stepsBlock(_ h: MaxxingHabit) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Steps").font(.headline)
            ForEach(Array(h.steps.enumerated()), id: \.offset) { i, s in
                HStack(alignment: .top, spacing: 8) {
                    Text("\(i + 1).")
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                    Text(s)
                }
            }
        }
    }

    private var skipBlock: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Skip these").font(.largeTitle.bold())
            ForEach(track.skip, id: \.self) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.what).font(.headline)
                    Text(item.why).foregroundStyle(.secondary)
                }
            }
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
