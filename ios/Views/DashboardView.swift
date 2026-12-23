import SwiftUI

struct DashboardView: View {
    @Bindable var dataStore: DataStore
    @Bindable var notificationService: NotificationService
    var syncService: SyncService
    var authService: AuthService
    let healthKitService: HealthKitService
    @State private var showAddDose = false
    @State private var showReminders = false
    @State private var showSettings = false

    private var topInsight: Insight? {
        InsightEngine.topInsights(
            doseEntries: dataStore.doseEntries,
            biometrics: dataStore.biometricEntries,
            labResults: dataStore.labResults,
            getName: { dataStore.substanceName(for: $0) }
        ).first
    }

    private var healthScore: Int? {
        guard let e = dataStore.biometricEntries.sorted(by: { $0.date > $1.date }).first else { return nil }
        var scores: [Double] = []
        if let v = e.sleepHours   { scores.append(min(100, (v / 8) * 100)) }
        if let v = e.steps        { scores.append(min(100, (Double(v) / 10000) * 100)) }
        if let v = e.heartRate    { scores.append(min(100, (60.0 / Double(v)) * 100)) }
        if let v = e.hrv          { scores.append(min(100, (v / 50) * 100)) }
        if let v = e.bloodOxygen  { scores.append(min(100, (v / 98) * 100)) }
        guard !scores.isEmpty else { return nil }
        return Int(scores.reduce(0, +) / Double(scores.count))
    }

    /// What was taken in the last 24 hours, newest first, each name once.
    private var activeNames: [String] {
        var seen = Set<String>()
        return dataStore.getActive()
            .sorted { $0.timestamp > $1.timestamp }
            .map { dataStore.substanceName(for: $0) }
            .filter { seen.insert($0).inserted }
    }

    /// The newest readings of one metric, oldest first, for the number and the bars beside it.
    private func series(_ value: (BiometricEntry) -> Double?) -> [(date: Date, value: Double)] {
        dataStore.biometricEntries
            .sorted { $0.date < $1.date }
            .compactMap { entry in value(entry).map { (entry.date, $0) } }
            .suffix(7)
    }

    private var recentEntries: [DoseEntry] {
        Array(dataStore.doseEntries.sorted { $0.timestamp > $1.timestamp }.prefix(5))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    doses
                    pinned
                    highlight
                    recent
                }
                .frame(maxWidth: 680)
                .padding(16)
                .frame(maxWidth: .infinity)
            }
            // The Health app's soft wash of colour behind the title.
            .background(alignment: .top) {
                LinearGradient(colors: [Color.accentColor.opacity(0.18), .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 320)
                    .ignoresSafeArea()
            }
            .background(Color.groupedBackground)
            .navigationTitle("Summary")
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .accessibilityLabel("Settings")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showReminders = true
                    } label: {
                        Image(systemName: "bell")
                            .accessibilityLabel("Reminders")
                    }
                }
            }
            .sheet(isPresented: $showAddDose) {
                AddDoseSheet(dataStore: dataStore)
                    .macSheetSize()
            }
            .sheet(isPresented: $showReminders) {
                RemindersView(notificationService: notificationService)
                    .macSheetSize()
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(dataStore: dataStore, syncService: syncService, authService: authService)
                    .macSheetSize()
            }
        }
    }

    // MARK: Sections

    private var doses: some View {
        let count = dataStore.getActive().count
        return SummaryCard(category: .medications, title: "Doses", detail: "Last 24 hours",
                           value: "\(count)", unit: count == 1 ? "dose" : "doses") {
            Text(activeNames.isEmpty ? "Nothing logged in the last 24 hours." : activeNames.joined(separator: ", "))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if dataStore.streakCount > 1 {
                Text("\(dataStore.streakCount) days in a row")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Button { showAddDose = true } label: {
                Text("Log a dose")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .foregroundStyle(.white)
                    .background(Color.accentColor, in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
    }

    private var pinned: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("Pinned")
            metric(.heart, "Heart Rate", "bpm", series { $0.heartRate.map(Double.init) })
            metric(.sleep, "Sleep", "hr", series { $0.sleepHours })
            metric(.activity, "Steps", "steps", series { $0.steps.map(Double.init) })
            if let score = healthScore {
                SummaryCard(category: .heart, title: "Health Score", value: "\(score)", unit: "of 100")
            }
            NavigationLink {
                BodyView(dataStore: dataStore, healthKitService: healthKitService)
            } label: {
                ShowAllRow("Show All Health Data")
            }
            .buttonStyle(.plain)
        }
    }

    private func metric(_ category: HealthCategory, _ title: String, _ unit: String,
                        _ points: [(date: Date, value: Double)]) -> some View {
        SummaryCard(category: category, title: title,
                    detail: points.last.map { $0.date.formatted(.dateTime.month(.abbreviated).day()) },
                    value: points.last?.value.formatted(.number.precision(.fractionLength(0...1))) ?? "No data",
                    unit: points.isEmpty ? nil : unit,
                    bars: points.map(\.value))
    }

    @ViewBuilder
    private var highlight: some View {
        if let insight = topInsight {
            let lab = insight.type == .labFlag || insight.type == .labTrend
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle("Highlights")
                SummaryCard(category: lab ? .labs : .heart, title: lab ? "Lab Results" : "Trends") {
                    Text(insight.title).font(.headline)
                    Text(insight.detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("Recent Doses")
            if recentEntries.isEmpty {
                Text("Nothing logged yet. Your doses will show here.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .summarySurface()
            } else {
                VStack(spacing: 0) {
                    ForEach(recentEntries) { entry in
                        if entry.id != recentEntries.first?.id { Divider().padding(.leading, 16) }
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(dataStore.substanceName(for: entry))
                                if let dose = entry.dose {
                                    Text("\(dose.formatted()) \(entry.unit ?? "")".trimmingCharacters(in: .whitespaces))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Text(entry.timestamp.formatted(.relative(presentation: .named)))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .accessibilityElement(children: .combine)
                    }
                }
                .summarySurface()
                NavigationLink {
                    HistoryView(dataStore: dataStore)
                } label: {
                    ShowAllRow("Show All Doses")
                }
                .buttonStyle(.plain)
            }
        }
    }
}
