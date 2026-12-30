#if os(iOS)
import Foundation
import WatchConnectivity

/// Keeps the watch's list in step with the phone, and takes the doses logged on the wrist.
@MainActor
final class WatchLink: NSObject, WCSessionDelegate {
    static let shared = WatchLink()
    private weak var store: DataStore?

    func attach(_ store: DataStore) {
        self.store = store
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
        send()
    }

    func send() {
        guard let store, WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated, session.isPaired, session.isWatchAppInstalled else { return }
        let entries = Array(store.doseEntries.sorted { $0.timestamp > $1.timestamp }.prefix(100))
        let names = Dictionary(entries.map { ($0.substanceKey, store.substanceName(for: $0)) }, uniquingKeysWith: { first, _ in first })
        let encoder = JSONEncoder()
        guard let e = try? encoder.encode(entries), let s = try? encoder.encode(store.substances), let n = try? encoder.encode(names) else { return }
        try? session.updateApplicationContext(["entries": e, "substances": s, "names": n])
    }

    private func take(_ data: Data) {
        guard let store, let entry = try? JSONDecoder().decode(DoseEntry.self, from: data),
              !store.doseEntries.contains(where: { $0.id == entry.id }) else { return }
        store.addDoseEntry(entry)
    }

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in self.send() }
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        Task { @MainActor in self.send() }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let data = userInfo["entry"] as? Data else { return }
        Task { @MainActor in self.take(data) }
    }
}
#endif
