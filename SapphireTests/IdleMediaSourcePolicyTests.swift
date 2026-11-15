import Foundation
import Testing
@testable import Sapphire

struct IdleMediaSourcePolicyTests {
    @Test func pausedCurrentSourceStaysWhenNothingIsPlaying() {
        #expect(IdleMediaSourcePolicy.keptKey(currentKey: "browser", listedKeys: ["browser", "spotify"]) == "browser")
    }

    @Test func missingCurrentSourceFallsThrough() {
        #expect(IdleMediaSourcePolicy.keptKey(currentKey: "browser", listedKeys: ["spotify"]) == nil)
        #expect(IdleMediaSourcePolicy.keptKey(currentKey: nil, listedKeys: ["spotify"]) == nil)
    }
}
