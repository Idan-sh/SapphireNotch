import Foundation

enum HUDKeyRouting {
    /// Consume a volume or brightness key only when Sapphire can draw the HUD for it.
    /// Pill HUDs are not tied to a notch window. Other styles need a visible notch on the cursor display,
    /// otherwise macOS should show its own OSD.
    static func shouldConsumeKey(style: HUDStyle, cursorDisplayHasVisibleNotch: Bool) -> Bool {
        if style == .pill { return true }
        return cursorDisplayHasVisibleNotch
    }
}
