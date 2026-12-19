import SwiftUI

struct MacDashboardView: View {
    @Bindable var dataStore: DataStore
    private var activePills: [String] {
        let cutoff = Date().addingTimeInterval(-24 * 3600)
        let active = dataStore.doseEntries.filter { $0.timestamp >= cutoff }
        return Array(Set(active.map { dataStore.substanceName(for: $0) })).sorted()
    }

    private var recentEntries: [DoseEntry] {
        Array(dataStore.doseEntries.sorted { $0.timestamp > $1.timestamp }.prefix(8))
    }

    private var topInsight: Insight? {
        InsightEngine.topInsights(
            doseEntries: dataStore.doseEntries,
            biometrics: dataStore.biometricEntries,
            labResults: dataStore.labResults,
            getName: { dataStore.substanceName(for: $0) }
        ).first
    }

    /// The newest readings of one metric, oldest first, for the number and the bars beside it.
    private func series(_ value: (BiometricEntry) -> Double?) -> [(date: Date, value: Double)] {
        dataStore.biometricEntries
            .sorted { $0.date < $1.date }
            .compactMap { entry in value(entry).map { (entry.date, $0) } }
            .suffix(7)
    }

    // Same cards as the iPhone's Summary, side by side where the window has room.
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 12, alignment: .top)], spacing: 12) {
                    doses
                    metric(.heart, "Heart Rate", "bpm", series { $0.heartRate.map(Double.init) })
                    metric(.sleep, "Sleep", "hr", series { $0.sleepHours })
                    metric(.activity, "Steps", "steps", series { $0.steps.map(Double.init) })
                }
                highlight
                recent
            }
            .frame(maxWidth: 960)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .background(Color.groupedBackground)
        .navigationTitle("Summary")
    }

    private var doses: some View {
        let cutoff = Date().addingTimeInterval(-24 * 3600)
        let count = dataStore.doseEntries.filter { $0.timestamp >= cutoff }.count
        return SummaryCard(category: .medications, title: "Doses", detail: "Last 24 hours",
                           value: "\(count)", unit: count == 1 ? "dose" : "doses") {
            Text(activePills.isEmpty ? "Log doses from the iPhone app." : activePills.joined(separator: ", "))
                .font(.subheadline)
                .foregroundStyle(.secondary)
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
            VStack(spacing: 0) {
                if recentEntries.isEmpty {
                    Text("No doses logged yet.")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                }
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
        }
    }
}
