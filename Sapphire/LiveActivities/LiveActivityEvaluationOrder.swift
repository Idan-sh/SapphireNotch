import Foundation

enum LiveActivityEvaluationOrder {
    /// The Focus row in settings maps to the mode-change toast. A running session follows that row
    /// instead of waiting until every other activity has been considered.
    static func expandingFocusSession(_ types: [ActivityType]) -> [ActivityType] {
        types.flatMap { type in
            type == .focusModeChange ? [type, .focusSession] : [type]
        }
    }
}
