import AppKit
import VigilDomain

public final class WorkspaceRunningApps: RunningApps {
    public init() {}

    public func runningBundleIDs() -> Set<String> {
        Set(NSWorkspace.shared.runningApplications.compactMap(\.bundleIdentifier))
    }
}
