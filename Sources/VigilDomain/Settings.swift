import Foundation

public enum AwakeDuration: Hashable, Codable, Sendable, Identifiable {
    case indefinite
    case minutes(Int)
    /// Until the clock time stored in `VigilSettings.untilMinute`.
    case untilTime

    /// Durations offered in Settings; the panel shows the ones the user picked.
    public static let choices: [Int] = [15, 30, 45, 60, 90, 120, 180, 240, 480]

    public var id: String { label }

    public func endDate(from now: Date, untilMinute: Int, calendar: Calendar = .current) -> Date? {
        switch self {
        case .indefinite:
            return nil
        case .minutes(let value):
            return now.addingTimeInterval(TimeInterval(value * 60))
        case .untilTime:
            let today = calendar.date(bySettingHour: untilMinute / 60, minute: untilMinute % 60, second: 0, of: now) ?? now
            return today > now ? today : calendar.date(byAdding: .day, value: 1, to: today)
        }
    }

    public var title: String {
        switch self {
        case .indefinite: "Until I turn it off"
        case .minutes(let value): Self.spoken(value)
        case .untilTime: "Until a set time"
        }
    }

    public var label: String {
        switch self {
        case .indefinite: "∞"
        case .minutes(let value) where value >= 60 && value % 60 == 0: "\(value / 60) h"
        case .minutes(let value) where value > 60: "\(value / 60) h \(value % 60)"
        case .minutes(let value): "\(value) min"
        case .untilTime: "Until"
        }
    }

    public static func spoken(_ minutes: Int) -> String {
        Duration.seconds(minutes * 60).formatted(.units(allowed: [.hours, .minutes], width: .wide))
    }
}

public struct AppRule: Hashable, Codable, Sendable, Identifiable {
    public var bundleID: String
    public var name: String
    public var id: String { bundleID }

    public init(bundleID: String, name: String) {
        self.bundleID = bundleID
        self.name = name
    }
}

public struct WorkSchedule: Hashable, Codable, Sendable {
    /// Calendar weekdays, 1 = Sunday … 7 = Saturday.
    public var weekdays: Set<Int>
    public var startMinute: Int
    public var endMinute: Int

    public init(weekdays: Set<Int> = [2, 3, 4, 5, 6], startMinute: Int = 9 * 60, endMinute: Int = 18 * 60) {
        self.weekdays = weekdays
        self.startMinute = startMinute
        self.endMinute = endMinute
    }

    public func contains(_ date: Date, calendar: Calendar = .current) -> Bool {
        let parts = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        guard let weekday = parts.weekday, weekdays.contains(weekday) else { return false }
        let minute = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        return startMinute <= endMinute
            ? (startMinute..<endMinute).contains(minute)
            : minute >= startMinute || minute < endMinute
    }
}

public struct VigilSettings: Hashable, Codable, Sendable {
    public var keepDisplayAwake = true
    public var lastDuration: AwakeDuration = .indefinite
    public var presenceEnabled = true
    public var presenceIdleSeconds = 60
    public var appRulesEnabled = false
    public var appRules: [AppRule] = AppRule.suggested
    public var scheduleEnabled = false
    public var schedule = WorkSchedule()
    public var hotkeyEnabled = true
    public var durationPresets: [Int] = [30, 60, 120]
    public var untilMinute = 18 * 60
    public var extendMinutes = 15

    public init() {}

    public var panelDurations: [AwakeDuration] {
        [.indefinite] + durationPresets.sorted().map(AwakeDuration.minutes) + [.untilTime]
    }
}

extension VigilSettings {
    private enum CodingKeys: String, CodingKey {
        case keepDisplayAwake, lastDuration, presenceEnabled, presenceIdleSeconds, appRulesEnabled, appRules
        case scheduleEnabled, schedule, hotkeyEnabled, durationPresets, untilMinute, extendMinutes
    }

    /// Missing keys fall back to defaults so new settings never wipe saved ones.
    public init(from decoder: Decoder) throws {
        self.init()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func read<T: Decodable>(_ key: CodingKeys, into value: inout T) {
            if let decoded = try? c.decodeIfPresent(T.self, forKey: key) { value = decoded }
        }
        read(.keepDisplayAwake, into: &keepDisplayAwake)
        read(.lastDuration, into: &lastDuration)
        read(.presenceEnabled, into: &presenceEnabled)
        read(.presenceIdleSeconds, into: &presenceIdleSeconds)
        read(.appRulesEnabled, into: &appRulesEnabled)
        read(.appRules, into: &appRules)
        read(.scheduleEnabled, into: &scheduleEnabled)
        read(.schedule, into: &schedule)
        read(.hotkeyEnabled, into: &hotkeyEnabled)
        read(.durationPresets, into: &durationPresets)
        read(.untilMinute, into: &untilMinute)
        read(.extendMinutes, into: &extendMinutes)
    }
}

public extension AppRule {
    static let suggested: [AppRule] = [
        AppRule(bundleID: "us.zoom.xos", name: "Zoom"),
        AppRule(bundleID: "com.apple.Keynote", name: "Keynote"),
        AppRule(bundleID: "com.obsproject.obs-studio", name: "OBS"),
    ]
}
