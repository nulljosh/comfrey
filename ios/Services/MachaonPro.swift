import StoreKit
import SwiftUI

/// Machaon Pro: patterns and lab charts. Logging, the interaction checker, tolerance, reminders, flagged
/// results and the CSV export stay free. Bought through the App Store; the purchase also goes to the server so it
/// works on the web, and Pro bought on the web works here.
@Observable
@MainActor
final class MachaonPro {
    static let shared = MachaonPro()
    nonisolated static let ids = ["com.heyitsmejosh.dose.pro.yearly", "com.heyitsmejosh.dose.pro.monthly"]
    /// The first build that sells Pro. Anyone who installed an earlier one keeps everything.
    /// iOS records CFBundleVersion, macOS CFBundleShortVersionString: that is what Apple compares.
    #if os(macOS)
    private static let paidFrom = "2.4.0"
    #else
    private static let paidFrom = "202612180000"
    #endif
    private static let key = "machaon.pro"

    /// Starts from the last known answer, so being offline never locks a paying person out.
    private(set) var isPro = UserDefaults.standard.bool(forKey: key)

    private init() {
        #if DEBUG
        if CommandLine.isUITestSnapshot { isPro = true }
        #endif
    }

    func check() async {
        #if DEBUG
        if CommandLine.isUITestSnapshot { return }
        #endif
        let signedIn = API.shared.userId != nil
        var owned = await Self.hadItBefore()
        for await result in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let tx) = result, Self.ids.contains(tx.productID), tx.revocationDate == nil else { continue }
            owned = true
            if signedIn, let body = try? JSONEncoder().encode(["jws": result.jwsRepresentation]) {
                _ = try? await API.shared.call("POST", "/pro/machaon/apple", json: body)
            }
        }
        struct Status: Decodable { let pro: Bool }
        if owned || !signedIn {
            isPro = owned
        } else if let data = try? await API.shared.call("GET", "/pro/machaon"),
                  let status = try? JSONDecoder().decode(Status.self, from: data) {
            isPro = status.pro
        }
        UserDefaults.standard.set(isPro, forKey: Self.key)
    }

    func bought() { isPro = true }

    private static func hadItBefore() async -> Bool {
        guard case .verified(let app)? = try? await AppTransaction.shared, app.environment == .production else { return false }
        return app.originalAppVersion.compare(paidFrom, options: .numeric) == .orderedAscending
    }
}

extension View {
    /// Keeps Pro right: at launch, when the account changes, and on renewals and Ask to Buy approvals.
    func tracksPro(account: String?) -> some View {
        task(id: account) {
            await MachaonPro.shared.check()
            for await update in StoreKit.Transaction.updates {
                if case .verified(let tx) = update { await tx.finish() }
                await MachaonPro.shared.check()
            }
        }
    }
}

/// Apple draws the plans, the trial line, Restore and the terms.
struct MachaonProView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        SubscriptionStoreView(productIDs: MachaonPro.ids) {
            VStack(spacing: 12) {
                Image(systemName: "chart.xyaxis.line")
                    .font(.system(size: 56, weight: .light))
                    .foregroundStyle(Color.accentColor)
                    .accessibilityHidden(true)
                Text("Machaon Pro").font(.largeTitle.bold())
                Text("See when you log, what you take most, how doses line up with your sleep and heart rate, and a chart for every lab marker.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Text("Logging, the interaction checker, tolerance and flagged results stay free.")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
            .padding(24)
        }
        .subscriptionStoreControlStyle(.picker)
        .subscriptionStoreButtonLabel(.multiline)
        .subscriptionStorePolicyDestination(url: URL(string: "https://machaon.jaybulb.com/privacy.html")!, for: .privacyPolicy)
        .subscriptionStorePolicyDestination(url: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!, for: .termsOfService)
        .storeButton(.visible, for: .restorePurchases)
        .storeButton(.visible, for: .cancellation)
        .onInAppPurchaseCompletion { _, result in
            guard case .success(.success(let purchase)) = result, case .verified(let tx) = purchase else { return }
            await tx.finish()
            MachaonPro.shared.bought()
            dismiss()
            await MachaonPro.shared.check()
        }
        #if os(macOS)
        .frame(width: 460, height: 620)
        #endif
    }
}

/// What Pro adds, where it would appear.
struct MachaonProCard: View {
    @State private var showingPlans = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("See your patterns with Machaon Pro").font(.headline)
            Text("When you log, what you take most, and a chart for every lab marker.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Button("See plans") { showingPlans = true }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .sheet(isPresented: $showingPlans) { MachaonProView() }
    }
}

/// The Settings row: get Pro, or that you have it.
struct MachaonProRow: View {
    @State private var showingPlans = false

    var body: some View {
        Group {
            if MachaonPro.shared.isPro {
                Label("You have Machaon Pro", systemImage: "checkmark.seal.fill")
            } else {
                Button("Get Machaon Pro") { showingPlans = true }
            }
        }
        .sheet(isPresented: $showingPlans) { MachaonProView() }
    }
}
