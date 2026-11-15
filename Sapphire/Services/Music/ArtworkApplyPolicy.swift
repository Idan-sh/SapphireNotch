import Foundation

enum ArtworkApplyPolicy {
    /// Spotify pins identity to the Connect URI. Other players republish the same song under a new content id when art arrives.
    static func trackIdentity(isSpotify: Bool, identity: String) -> String? {
        isSpotify ? identity : nil
    }
}
