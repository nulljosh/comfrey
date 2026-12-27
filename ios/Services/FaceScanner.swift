import AVFoundation
import Observation
import Vision

/// Runs the face scan: camera on, three-second count, five seconds of reading, camera off. Frames are read and dropped,
/// so no picture is ever kept.
@MainActor
@Observable
final class FaceScanner {
    enum Phase { case off, loading, ready, count, scan, done }

    private(set) var phase = Phase.off
    private(set) var hint = ""
    private(set) var isFramed = false
    private(set) var countdown = 0
    private(set) var elapsed = 0.0
    private(set) var error: String?
    private(set) var result: FaceScanResult?
    private(set) var session: AVCaptureSession?

    private var task: Task<Void, Never>?
    private var samples: [FaceSample] = []
    private var lastTime = 0.0
    private var goTime = 0.0

    var isLive: Bool { phase != .off && phase != .done }

    func start() {
        stop()
        error = nil
        result = nil
        samples = []
        elapsed = 0
        lastTime = 0
        hint = "Getting ready"
        isFramed = false
        phase = .loading
        task = Task { await run() }
    }

    func stop() {
        task?.cancel()
        task = nil
        session = nil
        if isLive { phase = .off }
    }

    func record() {
        guard phase == .ready, isFramed else { return }
        goTime = lastTime + 3
        countdown = 3
        phase = .count
    }

    private func run() async {
        let allowed = await AVCaptureDevice.requestAccess(for: .video)
        if Task.isCancelled { return }
        guard allowed else {
            #if os(macOS)
            fail("The camera is blocked. Allow it in System Settings, under Privacy & Security, then try again.")
            #else
            fail("The camera is blocked. Allow it in the Settings app, then try again.")
            #endif
            return
        }
        let camera = FaceCamera()
        session = camera.session
        for await frame in camera.frames() {
            if Task.isCancelled { break }
            take(frame)
            if !isLive { break }
        }
        camera.stop()
        if Task.isCancelled { return }
        session = nil
        if isLive { fail("No camera found on this device.") }
    }

    private func fail(_ message: String) {
        error = message
        phase = .off
    }

    private func take(_ frame: FaceFrame) {
        let step = min(max(frame.time - lastTime, 0), 0.1)
        lastTime = frame.time
        if phase == .loading { phase = .ready }
        if phase == .count {
            countdown = max(1, Int((goTime - frame.time).rounded(.up)))
            if frame.time >= goTime { phase = .scan }
        }
        isFramed = frame.problem == nil
        hint = frame.problem ?? readyHint
        // The clock waits while the face is out of frame.
        guard phase == .scan, let sample = frame.sample else { return }
        elapsed += step
        samples.append(sample)
        guard elapsed >= FaceScan.seconds else { return }
        result = FaceScan.results(samples)
        samples = []
        if result == nil {
            fail("That one didn't catch you facing the camera. Start by looking straight ahead.")
        } else {
            phase = .done
        }
    }

    private var readyHint: String {
        switch phase {
        case .scan: FaceScan.step(at: elapsed)
        case .count: "Hold still"
        default: "Ready when you are"
        }
    }
}

private struct FaceFrame: Sendable {
    let time: Double
    let problem: String?
    let sample: FaceSample?
}

/// The front camera (on a Mac, the default one) and Apple's face finder. Everything after `init` happens on `queue`, which is what makes it safe to share.
private final class FaceCamera: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "face-scan")
    private var continuation: AsyncStream<FaceFrame>.Continuation?

    /// Ends straight away when there is no camera to use.
    func frames() -> AsyncStream<FaceFrame> {
        let (stream, continuation) = AsyncStream.makeStream(of: FaceFrame.self, bufferingPolicy: .bufferingNewest(5))
        queue.async {
            self.continuation = continuation
            if self.connect() {
                self.session.startRunning()
            } else {
                continuation.finish()
            }
        }
        return stream
    }

    func stop() {
        queue.async {
            self.continuation?.finish()
            self.continuation = nil
            self.session.stopRunning()
        }
    }

    private func connect() -> Bool {
        #if os(macOS)
        let found = AVCaptureDevice.default(for: .video) // built in or plugged in
        #else
        let found = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
        #endif
        guard let device = found, let input = try? AVCaptureDeviceInput(device: device) else { return false }
        let output = AVCaptureVideoDataOutput()
        output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: queue)

        session.beginConfiguration()
        defer { session.commitConfiguration() }
        if session.canSetSessionPreset(.hd1280x720) { session.sessionPreset = .hd1280x720 }
        guard session.canAddInput(input), session.canAddOutput(output) else { return false }
        session.addInput(input)
        session.addOutput(output)

        // Upright and not mirrored, so the person's own right is on the left of the picture.
        guard let connection = output.connection(with: .video) else { return false }
        let angle = AVCaptureDevice.RotationCoordinator(device: device, previewLayer: nil).videoRotationAngleForHorizonLevelCapture
        if connection.isVideoRotationAngleSupported(angle) { connection.videoRotationAngle = angle }
        if connection.isVideoMirroringSupported {
            connection.automaticallyAdjustsVideoMirroring = false
            connection.isVideoMirrored = false
        }
        return true
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let continuation, let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let width = CVPixelBufferGetWidth(buffer), height = CVPixelBufferGetHeight(buffer)
        let request = VNDetectFaceLandmarksRequest()
        try? VNImageRequestHandler(cvPixelBuffer: buffer, orientation: .up).perform([request])
        let size = CGSize(width: width, height: height)
        let faces = (request.results ?? []).compactMap { Self.points($0, in: size) }
        let problem = FaceScan.framing(faces, width: Double(width), height: Double(height))
        let sample = problem == nil ? faces.first.flatMap { Self.read($0, from: buffer) } : nil
        let time = CMSampleBufferGetPresentationTimeStamp(sampleBuffer).seconds
        continuation.yield(FaceFrame(time: time, problem: problem, sample: sample))
    }

    private static func points(_ face: VNFaceObservation, in size: CGSize) -> FacePoints? {
        // Vision counts up from the bottom of the picture. Everything else here counts down from the top.
        func region(_ part: VNFaceLandmarkRegion2D?) -> [CGPoint] {
            (part?.pointsInImage(imageSize: size) ?? []).map { CGPoint(x: $0.x, y: size.height - $0.y) }
        }
        func centre(_ points: [CGPoint]) -> CGPoint {
            let count = CGFloat(max(points.count, 1))
            return CGPoint(x: points.map(\.x).reduce(0, +) / count, y: points.map(\.y).reduce(0, +) / count)
        }
        guard let marks = face.landmarks else { return nil }
        let outline = region(marks.faceContour)
        let brows = region(marks.leftEyebrow) + region(marks.rightEyebrow)
        let eyes = [region(marks.leftEye), region(marks.rightEye)]
        guard !brows.isEmpty, eyes.allSatisfy({ !$0.isEmpty }),
              let nose = region(marks.noseCrest).max(by: { $0.y < $1.y }),
              let chin = outline.max(by: { $0.y < $1.y }),
              let left = outline.map(\.x).min(), let right = outline.map(\.x).max()
        else { return nil }
        let sorted = eyes.map(centre).sorted { $0.x < $1.x }
        return FacePoints(eyeR: sorted[0], eyeL: sorted[1], brow: centre(brows), nose: nose, chin: chin, left: left, right: right)
    }

    private static func read(_ face: FacePoints, from buffer: CVPixelBuffer) -> FaceSample? {
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(buffer) else { return nil }
        let bytes = base.assumingMemoryBound(to: UInt8.self), row = CVPixelBufferGetBytesPerRow(buffer)
        return FaceScan.read(face, width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer)) { x, y in
            let at = y * row + x * 4 // blue, green, red
            return FacePixel(r: Double(bytes[at + 2]), g: Double(bytes[at + 1]), b: Double(bytes[at]))
        }
    }
}
