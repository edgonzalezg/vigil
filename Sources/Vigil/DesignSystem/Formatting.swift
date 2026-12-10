import Foundation
import VigilDomain

enum Formatting {
    static func countdown(_ seconds: TimeInterval) -> String {
        Duration.seconds(Int(seconds.rounded(.up))).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .abbreviated, maximumUnitCount: 2))
    }

    static func clock(_ minute: Int) -> String {
        String(format: "%02d:%02d", minute / 60, minute % 60)
    }

    static func weekdays(_ days: Set<Int>) -> String {
        let symbols = Calendar.current.shortWeekdaySymbols
        if days == [2, 3, 4, 5, 6] { return "\(symbols[1])–\(symbols[5])" }
        if days.count == 7 { return "Every day" }
        return days.sorted().map { symbols[$0 - 1] }.joined(separator: " ")
    }

    static func schedule(_ schedule: WorkSchedule) -> String {
        "\(weekdays(schedule.weekdays)) \(clock(schedule.startMinute))–\(clock(schedule.endMinute))"
    }
}
