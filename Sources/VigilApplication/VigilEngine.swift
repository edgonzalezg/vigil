import Foundation
import Observation
import VigilDomain

/// Decides when the Mac is held awake and when presence is nudged; adapters do the side effects.
@MainActor
@Observable
public final class VigilEngine {
    public private(set) var state = AwakeState()
    public private(set) var clock = Date()
    public var settings: VigilSettings {
        didSet { store.save(settings); evaluate() }
    }

    private var manualUntil: Date??
    private let sleepGuard: SleepGuard
    private let presence: PresenceKeeper
    private let apps: RunningApps
    private let store: SettingsStore
    private let now: () -> Date
    private var holding = false
    private var heldDisplay = false

    public init(sleepGuard: SleepGuard, presence: PresenceKeeper, apps: RunningApps, store: SettingsStore, now: @escaping () -> Date = Date.init) {
        self.sleepGuard = sleepGuard
        self.presence = presence
        self.apps = apps
        self.store = store
        self.now = now
        self.settings = store.load()
    }

    /// Refreshed every tick: macOS sends no notification when Accessibility access changes.
    public private(set) var presenceAuthorized = false

    public func start(_ duration: AwakeDuration) {
        manualUntil = .some(duration.endDate(from: now(), untilMinute: settings.untilMinute))
        if settings.lastDuration != duration { settings.lastDuration = duration } else { evaluate() }
    }

    /// Pushes a timed session's end later; does nothing for open-ended sessions.
    public func extend(byMinutes minutes: Int) {
        guard case .some(.some(let until)) = manualUntil else { return }
        manualUntil = .some(until.addingTimeInterval(TimeInterval(minutes * 60)))
        evaluate()
    }

    public func stop() {
        manualUntil = nil
        evaluate()
    }

    public func toggle() {
        manualUntil == nil ? start(settings.lastDuration) : stop()
    }

    public func requestPresenceAuthorization() { presence.requestAuthorization() }

    /// Called once per second by the app's ticker.
    public func tick() {
        clock = now()
        let authorized = presence.isAuthorized
        if authorized != presenceAuthorized { presenceAuthorized = authorized }
        evaluate()
        guard state.presenceActive, presenceAuthorized else { return }
        if presence.secondsSinceLastInput >= TimeInterval(settings.presenceIdleSeconds) { presence.nudge() }
    }

    public func remaining() -> TimeInterval? {
        guard case .some(.some(let until)) = manualUntil else { return nil }
        return max(0, until.timeIntervalSince(now()))
    }

    private func evaluate() {
        let date = now()
        if case .some(.some(let until)) = manualUntil, until <= date { manualUntil = nil }

        var reasons: [HoldReason] = []
        if let manual = manualUntil { reasons.append(.manual(until: manual)) }
        if settings.appRulesEnabled {
            let running = apps.runningBundleIDs()
            reasons += settings.appRules.filter { running.contains($0.bundleID) }.map { .app($0.name) }
        }
        if settings.scheduleEnabled, settings.schedule.contains(date) { reasons.append(.schedule) }

        let next = AwakeState(reasons: reasons, presenceActive: !reasons.isEmpty && settings.presenceEnabled)
        if next != state { state = next }
        apply()
    }

    private func apply() {
        let display = settings.keepDisplayAwake
        if state.isAwake, !holding || heldDisplay != display {
            sleepGuard.hold(keepDisplayAwake: display)
            holding = true
            heldDisplay = display
        } else if !state.isAwake, holding {
            sleepGuard.release()
            holding = false
        }
    }
}
