import Foundation

enum CalendarVisibilityFilter {
    // EventKit does not expose Calendar's sidebar visibility. Calendar stores
    // unchecked identifiers in this preference. Fail open if the shape changes.
    static let calendarPreferencesDomain = "com.apple.iCal"

    static func isVisible(
        calendarIdentifier: String,
        calendarPreferences: [String: Any]?
    ) -> Bool {
        guard let disabledCalendars = calendarPreferences?["DisabledCalendars"] as? [String: Any],
              let disabledIdentifiers = disabledCalendars["MainWindow"] as? [String] else {
            return true
        }
        return !disabledIdentifiers.contains(calendarIdentifier)
    }
}
