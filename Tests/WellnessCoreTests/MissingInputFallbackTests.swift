import XCTest
@testable import WellnessCore

final class MissingInputFallbackTests: XCTestCase {
    private let day = Date(timeIntervalSince1970: 1_700_000_000)

    func testUnavailableInputsAreNotMeasuredZero() throws {
        var unavailable = DailyWellnessRecord(date: day)
        unavailable.recalculateCoverage()
        var zero = DailyWellnessRecord(date: day, sleepMinutes: 0, steps: 0, screenTimeMinutes: 0)
        zero.recalculateCoverage()
        let unknownScore = CompetitionScoreEngine.dailyScore(for: unavailable)
        let zeroScore = CompetitionScoreEngine.dailyScore(for: zero)
        XCTAssertNil(unknownScore.sleepGoalMet)
        XCTAssertNil(unknownScore.stepsGoalMet)
        XCTAssertNil(unknownScore.screenTimeGoalMet)
        XCTAssertEqual(unknownScore.availableGoals, 0)
        XCTAssertEqual(zeroScore.availableGoals, 3)
        XCTAssertEqual(zeroScore.sleepGoalMet, false)
        XCTAssertEqual(zeroScore.stepsGoalMet, false)
        XCTAssertEqual(zeroScore.screenTimeGoalMet, true)
        XCTAssertEqual(unavailable.dataCoverage, 0)
        XCTAssertEqual(zero.dataCoverage, 1)
        let encoded = try JSONEncoder().encode(unavailable)
        let decoded = try JSONDecoder().decode(DailyWellnessRecord.self, from: encoded)
        XCTAssertNil(decoded.steps)
        XCTAssertNotEqual(decoded, zero)
    }

    func testDeniedOrEmptySourcesDoNotEarnScreenTimePointsOrCoverage() {
        var denied = DailyWellnessRecord(date: day, steps: 0)
        denied.recalculateCoverage()
        let score = CompetitionScoreEngine.dailyScore(for: denied)
        XCTAssertNil(score.screenTimeGoalMet)
        XCTAssertEqual(score.screenTimePoints, 0)
        XCTAssertEqual(score.availableGoals, 1)
        XCTAssertEqual(denied.dataCoverage, 1.0 / 3.0)
    }

    func testModelUnavailableBriefIsUsableWithoutMeasurements() throws {
        let summary = try XCTUnwrap(TrendEngine.summarize(records: [DailyWellnessRecord(date: day)]))
        let brief = WellnessInsightEngine.fallbackBrief(from: summary)
        XCTAssertEqual(brief.headline, "Measurements unavailable")
        XCTAssertTrue(brief.observation.contains("unknown, not zero"))
        XCTAssertFalse(brief.suggestedAction.isEmpty)
        XCTAssertFalse(brief.caution.isEmpty)
        XCTAssertEqual(brief, WellnessInsightEngine.fallbackBrief(from: summary))
    }

    func testModelUnavailableBriefRetainsMeasuredZeroAndPartialCoverage() throws {
        let earlier = DailyWellnessRecord(date: day.addingTimeInterval(-86_400), steps: 100)
        let today = DailyWellnessRecord(date: day, steps: 0)
        let summary = try XCTUnwrap(TrendEngine.summarize(records: [earlier, today]))
        XCTAssertNil(summary.sleep.current)
        XCTAssertNil(summary.screenTime.current)
        XCTAssertEqual(summary.steps.current, 0)
        let brief = WellnessInsightEngine.fallbackBrief(from: summary)
        XCTAssertEqual(brief.headline, "Today's wellness snapshot")
        XCTAssertTrue(brief.observation.contains("Steps was 0 steps"))
        XCTAssertFalse(brief.observation.contains("Sleep was 0"))
        XCTAssertFalse(brief.suggestedAction.isEmpty)
    }
}
