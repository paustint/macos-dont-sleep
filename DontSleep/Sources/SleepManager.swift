import Foundation
import IOKit.pwr_mgt

/// Manages macOS sleep prevention using IOKit power assertions.
final class SleepManager {
    private var assertionID: IOPMAssertionID = 0
    private(set) var isPreventingSleep = false

    /// Toggle sleep prevention on/off. Returns the new state.
    @discardableResult
    func toggle() -> Bool {
        if isPreventingSleep {
            disableSleepPrevention()
        } else {
            enableSleepPrevention()
        }
        return isPreventingSleep
    }

    func enableSleepPrevention() {
        guard !isPreventingSleep else { return }

        let reason = "DontSleep: User requested sleep prevention" as CFString
        let success = IOPMAssertionCreateWithName(
            kIOPMAssertionTypeNoDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            reason,
            &assertionID
        )

        if success == kIOReturnSuccess {
            isPreventingSleep = true
        }
    }

    func disableSleepPrevention() {
        guard isPreventingSleep else { return }

        IOPMAssertionRelease(assertionID)
        assertionID = 0
        isPreventingSleep = false
    }

    deinit {
        disableSleepPrevention()
    }
}
