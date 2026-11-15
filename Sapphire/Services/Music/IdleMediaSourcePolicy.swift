import Foundation

enum IdleMediaSourcePolicy {
    /// When nothing is playing, keep the current source if it is still listed.
    static func keptKey<S: Sequence>(currentKey: String?, listedKeys: S) -> String? where S.Element == String {
        guard let currentKey else { return nil }
        for key in listedKeys where key == currentKey {
            return currentKey
        }
        return nil
    }
}
