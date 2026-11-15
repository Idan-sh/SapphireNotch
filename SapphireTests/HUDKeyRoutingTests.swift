import Foundation
import Testing
@testable import Sapphire

struct HUDKeyRoutingTests {
    @Test func pillStyleIsHandledWithoutANotch() {
        #expect(HUDKeyRouting.shouldConsumeKey(style: .pill, cursorDisplayHasVisibleNotch: false))
    }

    @Test func otherStylesPassThroughWhenTheCursorDisplayHasNoNotch() {
        #expect(!HUDKeyRouting.shouldConsumeKey(style: .default, cursorDisplayHasVisibleNotch: false))
        #expect(HUDKeyRouting.shouldConsumeKey(style: .thin, cursorDisplayHasVisibleNotch: true))
    }
}
