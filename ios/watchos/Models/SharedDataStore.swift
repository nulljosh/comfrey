import Foundation
import Observation
import WatchConnectivity

/// The phone's doses and substances, kept on the watch. Doses logged here go back to the phone.
@MainActor
@Observable
final class SharedDataStore: NSObject, WCSessionDelegate {
    private(set) var substances: [WatchSubstance] = []
    private(set) var doseEntries: [WatchDoseEntry] = []
    private(set) var names: [String: String] = [:]

    @ObservationIgnored private let defaults = UserDefaults.standard

    override init() {
        super.init()
        // Screenshots and the landing page: sample doses, no phone needed.
        if ProcessInfo.processInfo.arguments.contains("-demo") {
            seedDemo()
            return
        }
        reload()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func reload() {
        substances = load([WatchSubstance].self, "dose.substances") ?? substances
        doseEntries = load([WatchDoseEntry].self, "dose.doseEntries") ?? doseEntries
        names = load([String: String].self, "dose.names") ?? names
    }

    private func load<T: Decodable>(_ type: T.Type, _ key: String) -> T? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(type, from: $0) }
    }

    func logDose(substanceName: String, substanceId: UUID, dose: Double?, unit: String?) {
        let entry = WatchDoseEntry(id: UUID(), substanceId: substanceId, builtInSubstanceId: nil, timestamp: Date(),
                                   notes: "", dose: dose, unit: unit, route: nil, rating: nil)
        doseEntries.append(entry)
        names[substanceId.uuidString] = substanceName
        save()
        guard let data = try? JSONEncoder().encode(entry), WCSession.isSupported() else { return }
        // Queued and delivered even if the phone is away now.
        WCSession.default.transferUserInfo(["entry": data])
    }

    var activeEntries: [WatchDoseEntry] {
        let now = Date()
        return doseEntries.filter { $0.timestamp >= now.addingTimeInterval(-24 * 60 * 60) && $0.timestamp <= now }
    }

    var doseCount: Int { activeEntries.count }

    var lastDoseName: String { recentEntries.first.map(substanceName(for:)) ?? "No recent dose" }

    var activePills: [ActivePill] {
        Dictionary(grouping: activeEntries, by: substanceName(for:)).map { ActivePill(name: $0.key, count: $0.value.count) }
            .sorted { $0.name < $1.name }
    }

    var recentEntries: [WatchDoseEntry] {
        doseEntries.sorted { $0.timestamp > $1.timestamp }
    }

    func substanceName(for entry: WatchDoseEntry) -> String {
        names[entry.builtInSubstanceId ?? entry.substanceId.uuidString]
            ?? substances.first { $0.id == entry.substanceId }?.name ?? "Unknown"
    }

    private func save() {
        defaults.set(try? JSONEncoder().encode(doseEntries), forKey: "dose.doseEntries")
        defaults.set(try? JSONEncoder().encode(names), forKey: "dose.names")
    }

    private func take(_ context: [String: Data]) {
        guard let data = context["entries"], let entries = try? JSONDecoder().decode([WatchDoseEntry].self, from: data) else { return }
        // Keep the doses still on their way to the phone.
        let waiting = WCSession.default.outstandingUserInfoTransfers
            .compactMap { $0.userInfo["entry"] as? Data }
            .compactMap { try? JSONDecoder().decode(WatchDoseEntry.self, from: $0) }
            .filter { entry in !entries.contains { $0.id == entry.id } }
        defaults.set(context["substances"], forKey: "dose.substances")
        defaults.set(context["names"], forKey: "dose.names")
        defaults.set(try? JSONEncoder().encode(entries + waiting), forKey: "dose.doseEntries")
        reload()
    }

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        guard let context = session.receivedApplicationContext as? [String: Data] else { return }
        Task { @MainActor in self.take(context) }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        guard let context = applicationContext as? [String: Data] else { return }
        Task { @MainActor in self.take(context) }
    }

    private func seedDemo() {
        let vitamin = WatchSubstance(id: UUID(), name: "Vitamin D3", category: "vitamin", dosage: 2000, unit: "IU", frequency: "Daily")
        let magnesium = WatchSubstance(id: UUID(), name: "Magnesium", category: "supplement", dosage: 400, unit: "mg", frequency: "Nightly")
        let omega = WatchSubstance(id: UUID(), name: "Omega-3", category: "supplement", dosage: 1, unit: "capsule", frequency: "Daily")
        substances = [vitamin, magnesium, omega]
        doseEntries = [(vitamin, -3600.0), (omega, -5 * 3600.0), (magnesium, -30 * 3600.0)].map { substance, age in
            WatchDoseEntry(id: UUID(), substanceId: substance.id, builtInSubstanceId: nil, timestamp: Date().addingTimeInterval(age),
                           notes: "", dose: substance.dosage, unit: substance.unit, route: nil, rating: nil)
        }
    }
}

struct WatchDoseEntry: Codable, Identifiable {
    var id: UUID
    var substanceId: UUID
    var builtInSubstanceId: String?
    var timestamp: Date
    var notes: String
    var dose: Double?
    var unit: String?
    var route: String?
    var rating: Int?
}

struct WatchSubstance: Codable, Identifiable {
    var id: UUID
    var name: String
    var category: String
    var dosage: Double
    var unit: String
    var frequency: String
}

struct ActivePill: Codable, Identifiable {
    let name: String
    let count: Int

    var id: String { name }
}
