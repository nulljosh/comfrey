import XCTest
@testable import Healstack

// The same checks as the web's src/test/faceScan.test.js.
final class FaceScanTests: XCTestCase {
    private func found(_ change: (inout FaceSample) -> Void = { _ in }) -> [String]? {
        scan(change)?.found.map(\.id)
    }

    private func scan(_ change: (inout FaceSample) -> Void) -> FaceScanResult? {
        let cheek = SkinPatch(light: 65, red: 12), under = SkinPatch(light: 62, red: 12)
        var sample = FaceSample(cheekR: cheek, cheekL: cheek, underR: under, underL: under,
                                forehead: SkinPatch(light: 66, red: 10), yaw: 0, roll: 0, peak: 220, shine: 0)
        change(&sample)
        return FaceScan.results(Array(repeating: sample, count: 30))
    }

    func testEvenFaceReadsClean() {
        XCTAssertEqual(found(), [])
    }

    func testDifferentFacesHearDifferentThings() {
        XCTAssertEqual(found { $0.underR.light = 50; $0.underL.light = 50 }, ["undereye"])
        XCTAssertEqual(found { $0.cheekR.red = 22; $0.cheekL.red = 22 }, ["redness"])
        XCTAssertEqual(found { $0.shine = 0.4; $0.roll = -6 }, ["shine", "tilt"])
    }

    func testOneRedCheekIsTheLight() {
        XCTAssertEqual(found { $0.cheekR.red = 25 }, [])
    }

    func testBadLightLeavesSkinOut() {
        let uneven = scan {
            $0.cheekR = SkinPatch(light: 75, red: 30)
            $0.cheekL = SkinPatch(light: 45, red: 30)
            $0.roll = 9
        }
        XCTAssertEqual(uneven?.light?.contains("brighter"), true)
        XCTAssertEqual(uneven?.found.map(\.id), ["tilt"])
        XCTAssertEqual(scan { $0.peak = 40; $0.shine = 0.5 }?.light?.contains("dark"), true)
    }

    func testNeedsFramesFacingTheCamera() {
        XCTAssertNil(scan { $0.yaw = 0.3 })
    }

    func testEveryFindingLeadsToAHabit() {
        let ids = MaxxingTrack.looks.habits.map(\.id)
        let all = [
            scan { $0.underR.light = 50; $0.underL.light = 50; $0.roll = 9 },
            scan { $0.cheekR.red = 22; $0.cheekL.red = 22; $0.shine = 0.4 },
        ].compactMap { $0 }.flatMap(\.found)
        XCTAssertEqual(all.count, 4)
        XCTAssertTrue(all.allSatisfy { ids.contains($0.habit) })
    }

    private let face = FacePoints(eyeR: CGPoint(x: 150, y: 200), eyeL: CGPoint(x: 250, y: 200), brow: CGPoint(x: 200, y: 170),
                                  nose: CGPoint(x: 200, y: 265), chin: CGPoint(x: 200, y: 350), left: 100, right: 300)

    func testReadsDarkerUndereyesOnLightAndDarkSkin() {
        for skin in [[224.0, 178, 150], [96.0, 62, 46]] {
            // Darker above y 240: the skin under the eyes is, the cheeks aren't.
            let sample = FaceScan.read(face, width: 400, height: 400) { _, y in
                let shade = y < 240 ? 0.7 : 1
                return FacePixel(r: skin[0] * shade, g: skin[1] * shade, b: skin[2] * shade)
            }
            XCTAssertGreaterThan(1 - sample.underR.light / sample.cheekR.light, 0.2)
            XCTAssertGreaterThan(1 - sample.underL.light / sample.cheekL.light, 0.2)
            XCTAssertEqual(sample.yaw, 0, accuracy: 0.001)
            XCTAssertEqual(sample.roll, 0, accuracy: 0.001)
        }
    }

    func testGuidesTheFramingAndTheTurn() {
        XCTAssertNil(FaceScan.framing([face], width: 400, height: 400))
        XCTAssertEqual(FaceScan.framing([], width: 400, height: 400), "Put your face in the picture")
        XCTAssertEqual(FaceScan.framing([face, face], width: 400, height: 400), "One face at a time")
        XCTAssertEqual(FaceScan.framing([face], width: 400, height: 2000), "Come a little closer")
        XCTAssertEqual([0, 3, 9].map(FaceScan.step(at:)),
                       ["Look straight ahead", "Turn a little to your left", "Now a little to your right"])
    }
}
