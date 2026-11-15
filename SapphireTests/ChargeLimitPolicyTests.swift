import Foundation
import Testing
@testable import Sapphire

struct ChargeLimitPolicyTests {
    @Test func fullLimitChargesWhileAwake() {
        let decision = ChargeLimitPolicy.awakeDecision(
            charge: 100,
            limit: 100,
            sailingEnabled: true,
            sailingLowerLimit: 10,
            isCharging: false
        )
        #expect(decision.shouldCharge)
        #expect(decision.state == .charging)
    }

    @Test func limitBelowFullStillInhibitsAndSails() {
        let held = ChargeLimitPolicy.awakeDecision(
            charge: 80,
            limit: 80,
            sailingEnabled: false,
            sailingLowerLimit: 10,
            isCharging: true
        )
        #expect(!held.shouldCharge)
        #expect(held.state == .inhibited)

        let sailing = ChargeLimitPolicy.awakeDecision(
            charge: 75,
            limit: 80,
            sailingEnabled: true,
            sailingLowerLimit: 10,
            isCharging: false
        )
        #expect(!sailing.shouldCharge)
        #expect(sailing.state == .sailing)

        let charging = ChargeLimitPolicy.awakeDecision(
            charge: 60,
            limit: 80,
            sailingEnabled: true,
            sailingLowerLimit: 10,
            isCharging: false
        )
        #expect(charging.shouldCharge)
        #expect(charging.state == .charging)
    }

    @Test func sleepTreatsFullLimitAsNoLimit() {
        #expect(!ChargeLimitPolicy.shouldInhibitForSleep(
            charge: 100, limit: 100, isCharging: false, stopChargingWhenSleeping: false
        ))
        #expect(ChargeLimitPolicy.shouldInhibitForSleep(
            charge: 40, limit: 100, isCharging: false, stopChargingWhenSleeping: true
        ))
        #expect(ChargeLimitPolicy.shouldInhibitForSleep(
            charge: 80, limit: 80, isCharging: false, stopChargingWhenSleeping: false
        ))
        #expect(ChargeLimitPolicy.shouldInhibitForSleep(
            charge: 50, limit: 80, isCharging: true, stopChargingWhenSleeping: false
        ))
        #expect(!ChargeLimitPolicy.shouldInhibitForSleep(
            charge: 50, limit: 80, isCharging: false, stopChargingWhenSleeping: false
        ))
    }

    @Test func fullLimitLeavesChargeKeysAloneUnlessReleasingOwnHold() {
        #expect(ChargeLimitPolicy.leavesChargingToMacOS(limit: 100, shouldCharge: true, holdApplied: false))
        #expect(!ChargeLimitPolicy.leavesChargingToMacOS(limit: 100, shouldCharge: true, holdApplied: true))
        #expect(!ChargeLimitPolicy.leavesChargingToMacOS(limit: 100, shouldCharge: false, holdApplied: false))
        #expect(!ChargeLimitPolicy.leavesChargingToMacOS(limit: 80, shouldCharge: true, holdApplied: false))
    }
}
