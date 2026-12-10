import IOKit.pwr_mgt
import VigilDomain

public final class IOKitSleepGuard: SleepGuard {
    private var assertion: IOPMAssertionID = 0

    public init() {}

    public func hold(keepDisplayAwake: Bool) {
        release()
        let type = keepDisplayAwake ? kIOPMAssertionTypePreventUserIdleDisplaySleep : kIOPMAssertionTypePreventUserIdleSystemSleep
        IOPMAssertionCreateWithName(type as CFString, IOPMAssertionLevel(kIOPMAssertionLevelOn), "Vigil keeps this Mac awake" as CFString, &assertion)
    }

    public func release() {
        guard assertion != 0 else { return }
        IOPMAssertionRelease(assertion)
        assertion = 0
    }

    deinit { release() }
}
