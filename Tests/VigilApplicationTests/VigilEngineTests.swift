import Foundation
import Testing
@testable import VigilApplication
import VigilDomain

@MainActor
final class Fakes: SleepGuard, PresenceKeeper, RunningApps, SettingsStore {
    var held: Bool?
    var nudges = 0
    var idle: TimeInterval = 0
    var running: Set<String> = []
    var stored = VigilSettings()

    func hold(keepDisplayAwake: Bool) { held = keepDisplayAwake }
    func release() { held = nil }
    var isAuthorized: Bool { true }
    var secondsSinceLastInput: TimeInterval { idle }
    func requestAuthorization() {}
    func nudge() { nudges += 1 }
    func runningBundleIDs() -> Set<String> { running }
    func load() -> VigilSettings { stored }
    func save(_ settings: VigilSettings) { stored = settings }
}

@MainActor
struct VigilEngineTests {
    let fakes = Fakes()
    var clock = Date(timeIntervalSince1970: 1_800_000_000)

    func engine(now: @escaping () -> Date) -> VigilEngine {
        VigilEngine(sleepGuard: fakes, presence: fakes, apps: fakes, store: fakes, now: now)
    }

    @Test func timedSessionExpires() {
        var date = clock
        let engine = engine { date }
        engine.start(.minutes(30))
        #expect(engine.state.isAwake)
        #expect(fakes.held == true)
        date += 30 * 60
        engine.tick()
        #expect(!engine.state.isAwake)
        #expect(fakes.held == nil)
    }

    @Test func presenceNudgesOnlyWhenIdleAndAwake() {
        let engine = engine { clock }
        fakes.idle = 120
        engine.tick()
        #expect(fakes.nudges == 0)
        engine.start(.indefinite)
        engine.tick()
        #expect(fakes.nudges == 1)
        fakes.idle = 5
        engine.tick()
        #expect(fakes.nudges == 1)
    }

    @Test func appRuleHoldsWhileAppRuns() {
        fakes.stored.appRulesEnabled = true
        fakes.stored.appRules = [AppRule(bundleID: "us.zoom.xos", name: "Zoom")]
        let engine = engine { clock }
        engine.tick()
        #expect(!engine.state.isAwake)
        fakes.running = ["us.zoom.xos"]
        engine.tick()
        #expect(engine.state.reasons == [.app("Zoom")])
    }

    @Test func scheduleSpansMidnight() {
        let calendar = Calendar(identifier: .gregorian)
        let schedule = WorkSchedule(weekdays: Set(1...7), startMinute: 22 * 60, endMinute: 6 * 60)
        let late = calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 23))!
        let noon = calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 12))!
        #expect(schedule.contains(late, calendar: calendar))
        #expect(!schedule.contains(noon, calendar: calendar))
    }

    @Test func toggleReusesLastDuration() {
        let engine = engine { clock }
        engine.start(.minutes(60))
        engine.toggle()
        #expect(!engine.state.isAwake)
        engine.toggle()
        #expect(engine.remaining() == 3600)
    }

    @Test func extendPushesDeadline() {
        let engine = engine { clock }
        engine.start(.minutes(30))
        engine.extend(byMinutes: 15)
        #expect(engine.remaining() == TimeInterval(45 * 60))
    }

    @Test func untilTimeRollsToTomorrowWhenPassed() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 19))!
        let end = AwakeDuration.untilTime.endDate(from: now, untilMinute: 18 * 60, calendar: calendar)!
        #expect(calendar.component(.day, from: end) == 11)
        #expect(calendar.component(.hour, from: end) == 18)
    }

    @Test func oldSettingsKeepValuesWhenNewKeysMissing() throws {
        let json = #"{"presenceIdleSeconds":120,"keepDisplayAwake":false}"#.data(using: .utf8)!
        let settings = try JSONDecoder().decode(VigilSettings.self, from: json)
        #expect(settings.presenceIdleSeconds == 120)
        #expect(!settings.keepDisplayAwake)
        #expect(settings.durationPresets == [30, 60, 120])
    }
}
