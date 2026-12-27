import Foundation

// Reads a five-second face scan, with the same rules and words as the web's src/lib/faceScan.js. House rule: no score,
// no rating, nothing about bones. Only things a person can change, and only comparisons within the same face, because a
// phone camera can't be trusted on absolute skin colour. The web's face shape tip is left out: its limits were set on
// MediaPipe's face outline, and Apple's Vision doesn't find the top of the forehead.

struct SkinPatch: Sendable {
    var light: Double
    var red: Double
}

struct FacePixel {
    let r: Double
    let g: Double
    let b: Double
}

/// What one frame says. "R" is the person's own right.
struct FaceSample: Sendable {
    var cheekR: SkinPatch
    var cheekL: SkinPatch
    var underR: SkinPatch
    var underL: SkinPatch
    var forehead: SkinPatch
    /// 0 facing the camera, above 0 turned to the person's own left.
    var yaw: Double
    var roll: Double
    var peak: Double
    var shine: Double
}

/// Where the face is in an unmirrored picture, in pixels from the top left.
struct FacePoints {
    var eyeR: CGPoint
    var eyeL: CGPoint
    var brow: CGPoint
    var nose: CGPoint
    var chin: CGPoint
    var left: Double
    var right: Double

    var roll: Double { atan2(Double(eyeL.y - eyeR.y), Double(eyeL.x - eyeR.x)) * 180 / Double.pi }
    var yaw: Double { (Double(nose.x) - left) / max(right - left, 1) - 0.5 }

    /// The hairline: the forehead is about half as tall as brow to chin.
    var top: CGPoint { above(brow, 0.5) }
    var forehead: CGPoint { above(brow, 0.25) }

    private func above(_ p: CGPoint, _ share: Double) -> CGPoint {
        let dx = Double(brow.x - chin.x), dy = Double(brow.y - chin.y)
        return CGPoint(x: Double(p.x) + dx * share, y: Double(p.y) + dy * share)
    }

    /// A spot measured in eye gaps from `p`, along the tilt of the face. `across` is towards the person's own left.
    func spot(_ p: CGPoint, across: Double, down: Double) -> CGPoint {
        let dx = Double(eyeL.x - eyeR.x), dy = Double(eyeL.y - eyeR.y)
        let moveX: Double = dx * across - dy * down
        let moveY: Double = dy * across + dx * down
        return CGPoint(x: Double(p.x) + moveX, y: Double(p.y) + moveY)
    }
}

struct FaceFinding: Identifiable, Sendable {
    let id: String
    let title: String
    let why: String
    let habit: String
}

struct FaceScanResult: Sendable {
    let found: [FaceFinding]
    /// Why skin was left out, or nil when the light was fine.
    let light: String?
    let turned: Bool
}

enum FaceScan {
    static let seconds = 5.0

    static func step(at time: Double) -> String {
        if time < 2.2 { return "Look straight ahead" }
        return time < 3.6 ? "Turn a little to your left" : "Now a little to your right"
    }

    /// What to fix before the scan can run, or nil when the face is well placed.
    static func framing(_ faces: [FacePoints], width: Double, height: Double) -> String? {
        guard let face = faces.first else { return "Put your face in the picture" }
        if faces.count > 1 { return "One face at a time" }
        let tall = Double(face.chin.y - face.top.y) / height
        let middle = (face.left + face.right) / 2 / width
        if tall < 0.28 { return "Come a little closer" }
        if tall > 0.85 || face.top.y < 0 || face.chin.y > height { return "Move back a little" }
        if middle < 0.25 || middle > 0.75 { return "Move to the middle" }
        return nil
    }

    /// Reads the skin in one frame. `pixel` gives the colour at x, y, each part from 0 to 255.
    static func read(_ face: FacePoints, width: Int, height: Int, pixel: (Int, Int) -> FacePixel) -> FaceSample {
        let radius = max(3, (face.right - face.left) * 0.035)
        let gap = max(1, Int(radius / 8))

        func disc(_ c: CGPoint) -> [Lab] {
            var out: [Lab] = []
            let cx = Double(c.x), cy = Double(c.y)
            for y in stride(from: Int(cy - radius), through: Int(cy + radius), by: gap) {
                for x in stride(from: Int(cx - radius), through: Int(cx + radius), by: gap) {
                    let inside = x >= 0 && y >= 0 && x < width && y < height
                    if inside && hypot(Double(x) - cx, Double(y) - cy) <= radius {
                        out.append(lab(pixel(x, y)))
                    }
                }
            }
            return out
        }
        func patch(_ d: [Lab]) -> SkinPatch { SkinPatch(light: median(d.map(\.l)), red: median(d.map(\.a))) }

        let cheekR = disc(face.spot(face.eyeR, across: -0.15, down: 0.6))
        let cheekL = disc(face.spot(face.eyeL, across: 0.15, down: 0.6))
        let forehead = disc(face.forehead)
        let skin = cheekR + cheekL
        let light = median(skin.map(\.l)), chroma = median(skin.map(\.chroma))
        // Shine is a reflection: much lighter than the cheeks and washed out.
        let zone = forehead + disc(face.nose) + disc(face.spot(face.nose, across: 0, down: -0.12))
        let shiny = zone.filter { $0.l > light + 14 && $0.chroma < chroma * 0.8 }

        return FaceSample(
            cheekR: patch(cheekR), cheekL: patch(cheekL),
            underR: patch(disc(face.spot(face.eyeR, across: 0, down: 0.24))),
            underL: patch(disc(face.spot(face.eyeL, across: 0, down: 0.24))),
            forehead: patch(forehead),
            yaw: face.yaw, roll: face.roll,
            peak: peak(face, width: width, height: height, pixel: pixel),
            shine: Double(shiny.count) / Double(max(zone.count, 1))
        )
    }

    /// Nil when too few frames faced the camera.
    static func results(_ samples: [FaceSample]) -> FaceScanResult? {
        let front = samples.filter { abs($0.yaw) < 0.09 }
        guard front.count >= 5 else { return nil }
        func mid(_ value: (FaceSample) -> Double) -> Double { median(front.map(value)) }

        let right = mid { $0.cheekR.light }, left = mid { $0.cheekL.light }
        // Turning shows each cheek flat to the camera, so those frames count towards that cheek.
        let redR = median(samples.filter { $0.yaw > -0.09 }.map { $0.cheekR.red - $0.forehead.red })
        let redL = median(samples.filter { $0.yaw < 0.09 }.map { $0.cheekL.red - $0.forehead.red })
        let underR = mid { 1 - $0.underR.light / max($0.cheekR.light, 1) }
        let underL = mid { 1 - $0.underL.light / max($0.cheekL.light, 1) }

        var light: String?
        if mid({ $0.peak }) < 90 {
            light = "It was too dark to read your skin. Face a window and scan again."
        } else if abs(right - left) / max((right + left) / 2, 1) > 0.35 {
            light = "One side of your face was much brighter, so skin was left out. Face a window and scan again."
        }

        // How far past its limit each reading is. Both sides have to show it, or it's the light. The limits are the web's.
        var readings: [(finding: FaceFinding, past: Double)] = [(tilt, abs(mid { $0.roll }) / 5)]
        if light == nil {
            readings.append((undereye, min(underR, underL) / 0.09))
            readings.append((redness, min(redR, redL) / 5))
            readings.append((shine, mid { $0.shine } / 0.08))
        }
        let found = readings.filter { $0.past > 1 }.sorted { $0.past > $1.past }.prefix(3).map { $0.finding }
        let turned = samples.contains { $0.yaw > 0.12 } && samples.contains { $0.yaw < -0.12 }
        return FaceScanResult(found: found, light: light, turned: turned)
    }

    private static let undereye = FaceFinding(
        id: "undereye", title: "Darker under your eyes",
        why: "The skin there is darker than your cheeks. Short sleep and allergies do it, and so does a light straight above you.",
        habit: "undereye")
    private static let redness = FaceFinding(
        id: "redness", title: "Redder cheeks",
        why: "Your cheeks are redder than your forehead. Sun, hot water and harsh products are common causes. "
            + "If it stays or stings, ask a pharmacist.",
        habit: "skincare")
    private static let shine = FaceFinding(
        id: "shine", title: "Shine on your forehead and nose",
        why: "Normal, and worse by the afternoon. A gentle cleanser and a light, oil-free moisturizer help more than scrubbing.",
        habit: "skincare")
    #if os(macOS)
    private static let camera = "Mac"
    #else
    private static let camera = "phone"
    #endif
    private static let tilt = FaceFinding(
        id: "tilt", title: "Your head leans",
        why: "It tips to one side when you look straight ahead. Check the \(camera) was level first. If it was, a posture reset helps.",
        habit: "face-pulls")

    private struct Lab {
        let l: Double
        let a: Double
        let b: Double
        var chroma: Double { hypot(a, b) }
    }

    private static func lab(_ p: FacePixel) -> Lab {
        func linear(_ value: Double) -> Double {
            let c = value / 255
            return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        func f(_ t: Double) -> Double { t > 0.008856 ? cbrt(t) : 7.787 * t + 16.0 / 116 }
        let r = linear(p.r), g = linear(p.g), b = linear(p.b)
        let sumX: Double = 0.4124 * r + 0.3576 * g + 0.1805 * b
        let sumY: Double = 0.2126 * r + 0.7152 * g + 0.0722 * b
        let sumZ: Double = 0.0193 * r + 0.1192 * g + 0.9505 * b
        let x = f(sumX / 0.9505), y = f(sumY), z = f(sumZ / 1.089)
        return Lab(l: 116 * y - 16, a: 500 * (x - y), b: 200 * (y - z))
    }

    /// The brightest green on the face, from a coarse grid.
    private static func peak(_ face: FacePoints, width: Int, height: Int, pixel: (Int, Int) -> FacePixel) -> Double {
        let x0 = max(0, Int(face.left)), x1 = min(width - 1, Int(face.right))
        let y0 = max(0, Int(face.top.y)), y1 = min(height - 1, Int(face.chin.y))
        var best = 0.0
        for y in stride(from: y0, through: y1, by: max(1, (y1 - y0) / 40)) {
            for x in stride(from: x0, through: x1, by: max(1, (x1 - x0) / 40)) {
                best = max(best, pixel(x, y).g)
            }
        }
        return best
    }

    private static func median(_ values: [Double]) -> Double {
        values.isEmpty ? 0 : values.sorted()[values.count / 2]
    }
}
