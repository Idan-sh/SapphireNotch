import Foundation
import Testing
@testable import Sapphire

struct ActivityTransitionMotionTests {
    @Test func reduceMotionSkipsBlurAndScale() {
        #expect(ActivityTransitionMotion.animatesBlurAndScale(reduceMotion: false))
        #expect(!ActivityTransitionMotion.animatesBlurAndScale(reduceMotion: true))
    }
}
