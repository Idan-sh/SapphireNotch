import Foundation
import Testing
@testable import Sapphire

struct ArtworkApplyPolicyTests {
    @Test func onlySpotifyKeepsTrackIdentity() {
        #expect(ArtworkApplyPolicy.trackIdentity(isSpotify: true, identity: "cid:1") == "cid:1")
        #expect(ArtworkApplyPolicy.trackIdentity(isSpotify: false, identity: "cid:2") == nil)
    }
}
