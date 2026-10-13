import Foundation
import Testing
@testable import Sapphire

struct CaffeinateProcessReaperTests {
    @Test func displayAndSystemCaffeinateIsManaged() {
        #expect(CaffeineManager.isManagedCaffeinateCommand("/usr/bin/caffeinate -d -i -m -s"))
    }

    @Test func systemOnlyCaffeinateIsManaged() {
        #expect(CaffeineManager.isManagedCaffeinateCommand("/usr/bin/caffeinate -i -m -s"))
    }

    @Test func caffeinateTiedToParentPidIsManaged() {
        #expect(CaffeineManager.isManagedCaffeinateCommand("/usr/bin/caffeinate -d -i -m -s -w 2188"))
        #expect(CaffeineManager.isManagedCaffeinateCommand("/usr/bin/caffeinate -i -m -s -w 2188"))
    }

    @Test func unrelatedCaffeinateCommandsAreLeftAlone() {
        #expect(CaffeineManager.isManagedCaffeinateCommand("/usr/bin/caffeinate -u -t 1") == false)
        #expect(CaffeineManager.isManagedCaffeinateCommand("/usr/bin/caffeinate -i make") == false)
        #expect(CaffeineManager.isManagedCaffeinateCommand("/usr/bin/caffeinate -d -i -m -s sleep 10") == false)
        #expect(CaffeineManager.isManagedCaffeinateCommand("caffeinate") == false)
    }
}
