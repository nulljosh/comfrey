import AVFoundation
import SwiftUI

/// Five seconds of the front camera, then a few things to work on. Never a score.
struct FaceScanView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var scanner = FaceScanner()

    var body: some View {
        container
            .navigationTitle("Face scan")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .onDisappear { scanner.stop() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .background { scanner.stop() }
            }
    }

    // A grouped form on the Mac, so long lines wrap.
    private var container: some View {
        #if os(macOS)
        Form { content }.formStyle(.grouped)
        #else
        List { content }
        #endif
    }

    @ViewBuilder
    private var content: some View {
        if let result = scanner.result {
            FaceScanResults(result: result) { scanner.start() }
        } else {
            scanSection
        }
    }

    private var scanSection: some View {
        Section {
            if let session = scanner.session {
                preview(session)
                    .overlay {
                        if scanner.phase == .count {
                            Text("\(scanner.countdown)")
                                .font(.system(size: 96, weight: .bold))
                                .foregroundStyle(.white)
                                .shadow(radius: 8)
                        }
                    }
                    .listRowInsets(EdgeInsets())
                    .accessibilityLabel("Camera picture")
            }
            if scanner.isLive {
                Text(scanner.hint)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            if scanner.phase == .scan {
                ProgressView(value: min(scanner.elapsed, FaceScan.seconds), total: FaceScan.seconds)
            }
            if let error = scanner.error {
                Text(error).foregroundStyle(.red)
            }
            if scanner.isLive {
                Button("Start the five-second scan") { scanner.record() }
                    .disabled(scanner.phase != .ready || !scanner.isFramed)
            } else {
                Button("Turn on camera") { scanner.start() }
            }
        } header: {
            Text("Five seconds, then a few things to work on. No score.").textCase(nil)
        } footer: {
            Text("It runs on this device. No picture or video is saved or sent.")
        }
    }

    // A Mac camera is wide, an iPhone held upright is tall.
    private func preview(_ session: AVCaptureSession) -> some View {
        #if os(macOS)
        CameraPreview(session: session, hasPicture: scanner.phase != .loading)
            .aspectRatio(16.0 / 9, contentMode: .fit)
        #else
        CameraPreview(session: session)
            .aspectRatio(0.8, contentMode: .fit)
        #endif
    }
}

private struct FaceScanResults: View {
    let result: FaceScanResult
    let again: () -> Void
    // Same key as MaxxingView, so a habit added here shows up there.
    @AppStorage("maxxing.plan.looks") private var planRaw = MaxxingTrack.looks.starter.joined(separator: ",")
    @State private var next: MaxxingHabit?

    private var plan: [String] { planRaw.split(separator: ",").map(String.init) }

    private var heading: String {
        if !result.found.isEmpty { return "What you could work on" }
        return result.light == nil ? "Nothing stood out" : "Try better light"
    }

    private var turnNote: String {
        result.turned ? "" : "You didn't turn both ways, so this is mostly from the front. "
    }

    var body: some View {
        Section(heading) {
            if let light = result.light { Text(light) }
            if result.found.isEmpty && result.light == nil {
                Text("Your scan had nothing to point out.")
            }
        }
        .onAppear(perform: chooseNext)
        ForEach(result.found) { finding in
            if let habit = find(finding.habit) {
                Section {
                    Text(finding.title).font(.headline)
                    Text(finding.why)
                    if let first = habit.steps.first { Text("Start with: \(first).") }
                    pickButton(habit)
                }
            }
        }
        if let next {
            Section {
                Text(next.title).font(.headline)
                Text("Not from your scan. It has strong evidence for just about everyone. \(next.summary)")
                pickButton(next)
            }
        }
        Section {
            Button("Scan again", action: again)
        } footer: {
            Text(turnNote + "A camera can be wrong, and it misses redness on darker skin. This is not a medical check. "
                + "If something on your skin changes, bleeds or won't heal, see a doctor.")
        }
    }

    private func find(_ id: String) -> MaxxingHabit? { MaxxingTrack.looks.habits.first { $0.id == id } }

    // Chosen once, so adding it to the day doesn't swap it for another.
    private func chooseNext() {
        guard next == nil, result.found.isEmpty else { return }
        next = ["cardio", "strength", "diet", "sleep"].first { !plan.contains($0) }.flatMap { find($0) }
    }

    private func pickButton(_ habit: MaxxingHabit) -> some View {
        let isPicked = plan.contains(habit.id)
        let isFull = plan.count >= MaxxingTrack.maxPlan
        return Button(isPicked ? "In your day" : isFull ? "Your day is full" : "Add to my day") {
            planRaw = (plan + [habit.id]).joined(separator: ",")
        }
        .disabled(isPicked || isFull)
    }
}

#if os(macOS)
private struct CameraPreview: NSViewRepresentable {
    let session: AVCaptureSession
    /// The connection to mirror only exists once frames arrive, so this changing brings `updateNSView` back.
    let hasPicture: Bool

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        view.layer = preview
        view.wantsLayer = true
        return view
    }

    func updateNSView(_ view: NSView, context: Context) {
        guard let preview = view.layer as? AVCaptureVideoPreviewLayer else { return }
        if preview.session !== session { preview.session = session }
        // Like a mirror. Only the picture on screen: the frames that get read stay unmirrored.
        guard hasPicture, let connection = preview.connection, connection.isVideoMirroringSupported else { return }
        connection.automaticallyAdjustsVideoMirroring = false
        connection.isVideoMirrored = true
    }
}
#else
private struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.preview?.videoGravity = .resizeAspectFill
        view.preview?.session = session
        return view
    }

    func updateUIView(_ view: PreviewView, context: Context) {
        if view.preview?.session !== session { view.preview?.session = session }
    }

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var preview: AVCaptureVideoPreviewLayer? { layer as? AVCaptureVideoPreviewLayer }
    }
}
#endif
