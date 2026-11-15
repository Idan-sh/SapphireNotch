import Foundation

enum ActivityTransitionMotion {
    static func animatesBlurAndScale(reduceMotion: Bool) -> Bool {
        !reduceMotion
    }
}
