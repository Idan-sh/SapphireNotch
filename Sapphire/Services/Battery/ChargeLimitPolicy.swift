import Foundation

enum ChargeLimitPolicy {
    /// A 100% limit means no limit. Holding the battery there cuts AC power on machines without a charge-inhibit key.
    static func awakeDecision(
        charge: Int,
        limit: Int,
        sailingEnabled: Bool,
        sailingLowerLimit: Int,
        isCharging: Bool
    ) -> (shouldCharge: Bool, state: ManagementState) {
        guard limit < 100 else { return (true, .charging) }
        if charge >= limit { return (false, .inhibited) }
        if sailingEnabled && charge >= limit - sailingLowerLimit && !isCharging {
            return (false, .sailing)
        }
        return (true, .charging)
    }

    static func shouldInhibitForSleep(
        charge: Int,
        limit: Int,
        isCharging: Bool,
        stopChargingWhenSleeping: Bool
    ) -> Bool {
        stopChargingWhenSleeping || (limit < 100 && (charge >= limit || isCharging))
    }

    /// At 100% there is nothing to enforce. Writing the charge keys can clear a limit macOS set itself,
    /// so they stay untouched unless Sapphire still has to release a hold it applied.
    static func leavesChargingToMacOS(limit: Int, shouldCharge: Bool, holdApplied: Bool) -> Bool {
        limit >= 100 && shouldCharge && !holdApplied
    }
}
