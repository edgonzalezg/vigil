import Foundation

public enum HoldReason: Hashable, Sendable {
    case manual(until: Date?)
    case app(String)
    case schedule
}

public struct AwakeState: Hashable, Sendable {
    public var reasons: [HoldReason]
    public var presenceActive: Bool

    public init(reasons: [HoldReason] = [], presenceActive: Bool = false) {
        self.reasons = reasons
        self.presenceActive = presenceActive
    }

    public var isAwake: Bool { !reasons.isEmpty }

    public var manualDeadline: Date?? {
        for case .manual(let until) in reasons { return .some(until) }
        return nil
    }
}
