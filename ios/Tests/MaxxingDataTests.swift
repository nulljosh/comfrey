import XCTest
@testable import Healstack

final class MaxxingDataTests: XCTestCase {
    func testHabitIdsAreUniqueAcrossBothTracks() {
        // Both tracks save ticks in one place, so a shared id would tick two habits at once.
        let ids = (MaxxingTrack.looks.habits + MaxxingTrack.life.habits).map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
    }

    func testStarterHabitsExistAndFitThePlan() {
        for track in [MaxxingTrack.looks, .life] {
            let ids = track.habits.map(\.id)
            XCTAssertTrue(track.starter.allSatisfy(ids.contains))
            XCTAssertLessThanOrEqual(track.starter.count, MaxxingTrack.maxPlan)
        }
    }
}
