//
//  WindowDragSnapActivationTests.swift
//  SapphireTests
//

import CoreGraphics
import Testing
@testable import Sapphire

struct WindowDragSnapActivationTests {
    private let appBar = CGRect(x: 500, y: 800, width: 200, height: 32)

    @Test func pointerOnTheAppBarCounts() {
        #expect(WindowDragSnapActivation.pointerIsOverAppBar(CGPoint(x: 600, y: 816), appBarFrame: appBar))
    }

    @Test func pointerJustBelowTheAppBarStillCounts() {
        let below = appBar.minY - WindowDragSnapActivation.appBarSlop.height + 4
        #expect(WindowDragSnapActivation.pointerIsOverAppBar(CGPoint(x: 600, y: below), appBarFrame: appBar))
    }

    @Test func pointerElsewhereOnTheDisplayDoesNotCount() {
        #expect(!WindowDragSnapActivation.pointerIsOverAppBar(CGPoint(x: 600, y: 400), appBarFrame: appBar))
        #expect(!WindowDragSnapActivation.pointerIsOverAppBar(CGPoint(x: 40, y: 860), appBarFrame: appBar))
    }

    @Test func missingAppBarDoesNotCount() {
        #expect(!WindowDragSnapActivation.pointerIsOverAppBar(CGPoint(x: 600, y: 816), appBarFrame: .null))
        #expect(!WindowDragSnapActivation.pointerIsOverAppBar(CGPoint(x: 0, y: 0), appBarFrame: .zero))
    }

    @Test func draggingElsewhereDoesNotOpenTheOverlay() {
        let decision = WindowDragSnapActivation.evaluate(dragging(overAppBar: false))
        #expect(!decision.shouldPresent)
        #expect(!decision.isAdmittedOnThisDisplay)
    }

    @Test func draggingOntoTheAppBarOpensTheOverlay() {
        let decision = WindowDragSnapActivation.evaluate(dragging(overAppBar: true))
        #expect(decision.shouldPresent)
        #expect(decision.isAdmittedOnThisDisplay)
    }

    @Test func overlayStaysOpenWhileMovingFromTheBarToAZone() {
        let decision = WindowDragSnapActivation.evaluate(dragging(
            overAppBar: false,
            wasAdmitted: true
        ))
        #expect(decision.shouldPresent)
        #expect(decision.isAdmittedOnThisDisplay)
    }

    @Test func leavingTheDisplayClosesTheOverlayUntilTheBarIsHitAgain() {
        let left = WindowDragSnapActivation.evaluate(dragging(
            onDisplay: false,
            overAppBar: false,
            wasAdmitted: true
        ))
        #expect(!left.shouldPresent)
        #expect(!left.isAdmittedOnThisDisplay)

        let returned = WindowDragSnapActivation.evaluate(dragging(
            overAppBar: false,
            wasAdmitted: left.isAdmittedOnThisDisplay
        ))
        #expect(!returned.shouldPresent)
        #expect(!returned.isAdmittedOnThisDisplay)
    }

    @Test func commandHidesTheOverlayAndRestoresItWithoutAnotherBarHit() {
        let hidden = WindowDragSnapActivation.evaluate(dragging(
            overAppBar: false,
            wasAdmitted: true,
            commandHidden: true
        ))
        #expect(!hidden.shouldPresent)
        #expect(hidden.isAdmittedOnThisDisplay)

        let restored = WindowDragSnapActivation.evaluate(dragging(
            overAppBar: false,
            wasAdmitted: hidden.isAdmittedOnThisDisplay
        ))
        #expect(restored.shouldPresent)
    }

    @Test func commandBeforeTheBarDoesNotOpenTheOverlay() {
        let held = WindowDragSnapActivation.evaluate(dragging(
            overAppBar: true,
            commandHidden: true
        ))
        #expect(!held.shouldPresent)
        #expect(!held.isAdmittedOnThisDisplay)

        let released = WindowDragSnapActivation.evaluate(dragging(
            overAppBar: false,
            wasAdmitted: held.isAdmittedOnThisDisplay
        ))
        #expect(!released.shouldPresent)
    }

    @Test func escapeKeepsTheOverlayClosedForTheRestOfTheDrag() {
        let dismissed = WindowDragSnapActivation.evaluate(dragging(
            overAppBar: true,
            wasAdmitted: true,
            dismissed: true
        ))
        #expect(!dismissed.shouldPresent)
        #expect(!dismissed.isAdmittedOnThisDisplay)
    }

    @Test func anotherOpenNotchPanelBlocksANewOpen() {
        let blocked = WindowDragSnapActivation.evaluate(dragging(
            overAppBar: true,
            blockedByOtherContent: true
        ))
        #expect(!blocked.shouldPresent)
        #expect(!blocked.isAdmittedOnThisDisplay)
    }

    @Test func anOpenOverlayStaysUpIfOtherContentAppears() {
        let decision = WindowDragSnapActivation.evaluate(dragging(
            overAppBar: false,
            wasAdmitted: true,
            blockedByOtherContent: true
        ))
        #expect(decision.shouldPresent)
        #expect(decision.isAdmittedOnThisDisplay)
    }

    @Test func disabledFeatureAndEndedDragNeverOpen() {
        var disabled = dragging(overAppBar: true, wasAdmitted: true)
        disabled.featureEnabled = false
        #expect(!WindowDragSnapActivation.evaluate(disabled).shouldPresent)

        var ended = dragging(overAppBar: true, wasAdmitted: true)
        ended.isDragging = false
        let decision = WindowDragSnapActivation.evaluate(ended)
        #expect(!decision.shouldPresent)
        #expect(!decision.isAdmittedOnThisDisplay)
    }

    private func dragging(
        onDisplay: Bool = true,
        overAppBar: Bool,
        wasAdmitted: Bool = false,
        commandHidden: Bool = false,
        dismissed: Bool = false,
        blockedByOtherContent: Bool = false
    ) -> WindowDragSnapActivation.Input {
        WindowDragSnapActivation.Input(
            isDragging: true,
            featureEnabled: true,
            pointerIsOnThisDisplay: onDisplay,
            pointerIsOverAppBar: overAppBar,
            wasAdmittedOnThisDisplay: wasAdmitted,
            isCommandHidden: commandHidden,
            isDismissedForThisDrag: dismissed,
            isBlockedByOtherContent: blockedByOtherContent
        )
    }
}
