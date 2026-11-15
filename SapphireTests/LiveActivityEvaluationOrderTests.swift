import Testing
@testable import Sapphire

struct LiveActivityEvaluationOrderTests {
    @Test func focusSessionFollowsTheFocusRow() {
        let ordered = LiveActivityEvaluationOrder.expandingFocusSession([.music, .focusModeChange, .calendar])
        #expect(ordered == [.music, .focusModeChange, .focusSession, .calendar])
    }

    @Test func otherRowsStaySingle() {
        #expect(LiveActivityEvaluationOrder.expandingFocusSession([.music, .weather]) == [.music, .weather])
    }
}
