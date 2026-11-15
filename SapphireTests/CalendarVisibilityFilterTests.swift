import Foundation
import Testing
@testable import Sapphire

struct CalendarVisibilityFilterTests {
    @Test func missingPreferencesStayVisible() {
        #expect(CalendarVisibilityFilter.isVisible(calendarIdentifier: "home", calendarPreferences: nil))
        #expect(CalendarVisibilityFilter.isVisible(calendarIdentifier: "home", calendarPreferences: [:]))
        #expect(CalendarVisibilityFilter.isVisible(
            calendarIdentifier: "home",
            calendarPreferences: ["DisabledCalendars": "not-a-dictionary"]
        ))
    }

    @Test func uncheckedCalendarIsHidden() {
        let preferences: [String: Any] = [
            "DisabledCalendars": ["MainWindow": ["work", "birthdays"]]
        ]
        #expect(!CalendarVisibilityFilter.isVisible(calendarIdentifier: "work", calendarPreferences: preferences))
        #expect(CalendarVisibilityFilter.isVisible(calendarIdentifier: "home", calendarPreferences: preferences))
    }
}
