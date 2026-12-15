//
//  WindowDragSnapActivation.swift
//  Sapphire
//

import CoreGraphics

/// Decides when a window drag may open Snap Zones.
///
/// Dragging a window anywhere on the display must not open the overlay.
/// The pointer has to land on this display's app bar first. After that, the
/// overlay stays up so the pointer can move down into a zone. Leaving the
/// display requires a new hit on that display's bar. Command hides it until
/// the key is released. Escape keeps it closed for the rest of the drag.
enum WindowDragSnapActivation {
    /// Room around the resting app bar. Enough for a title-bar pointer aimed
    /// at the bar, and not enough to cover the working area of the display.
    static let appBarSlop = CGSize(width: 20, height: 28)

    struct Input: Equatable {
        var isDragging: Bool
        var featureEnabled: Bool
        var pointerIsOnThisDisplay: Bool
        var pointerIsOverAppBar: Bool
        var wasAdmittedOnThisDisplay: Bool
        var isCommandHidden: Bool
        var isDismissedForThisDrag: Bool
        var isBlockedByOtherContent: Bool
    }

    struct Decision: Equatable {
        var shouldPresent: Bool
        var isAdmittedOnThisDisplay: Bool
    }

    static func pointerIsOverAppBar(
        _ point: CGPoint,
        appBarFrame: CGRect,
        slop: CGSize = appBarSlop
    ) -> Bool {
        guard isUsable(appBarFrame),
              point.x.isFinite, point.y.isFinite,
              slop.width.isFinite, slop.height.isFinite,
              slop.width >= 0, slop.height >= 0 else { return false }
        return appBarFrame.insetBy(dx: -slop.width, dy: -slop.height).contains(point)
    }

    static func evaluate(_ input: Input) -> Decision {
        guard input.isDragging, input.featureEnabled, input.pointerIsOnThisDisplay else {
            return Decision(shouldPresent: false, isAdmittedOnThisDisplay: false)
        }
        if input.isDismissedForThisDrag {
            return Decision(shouldPresent: false, isAdmittedOnThisDisplay: false)
        }

        let canAdmit = !input.isCommandHidden && !input.isBlockedByOtherContent
        let admitted = input.wasAdmittedOnThisDisplay || (input.pointerIsOverAppBar && canAdmit)
        return Decision(
            shouldPresent: admitted && !input.isCommandHidden,
            isAdmittedOnThisDisplay: admitted
        )
    }

    private static func isUsable(_ frame: CGRect) -> Bool {
        frame.origin.x.isFinite && frame.origin.y.isFinite
            && frame.size.width.isFinite && frame.size.height.isFinite
            && frame.width > 1 && frame.height > 1
    }
}
