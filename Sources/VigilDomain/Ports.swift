import Foundation

public protocol SleepGuard: AnyObject {
    func hold(keepDisplayAwake: Bool)
    func release()
}

public protocol PresenceKeeper: AnyObject {
    var isAuthorized: Bool { get }
    var secondsSinceLastInput: TimeInterval { get }
    func requestAuthorization()
    func nudge()
}

public protocol RunningApps: AnyObject {
    func runningBundleIDs() -> Set<String>
}

public protocol LoginItem: AnyObject {
    var isEnabled: Bool { get }
    func setEnabled(_ enabled: Bool) throws
}

public protocol SettingsStore: AnyObject {
    func load() -> VigilSettings
    func save(_ settings: VigilSettings)
}
