import ApplicationServices
import CoreGraphics
import VigilDomain

/// Posts a one-pixel round-trip mouse move; chat apps read this as user input.
public final class EventPresenceKeeper: PresenceKeeper {
    private static let anyInput = CGEventType(rawValue: ~0)!

    public init() {}

    public var isAuthorized: Bool { AXIsProcessTrusted() }

    public var secondsSinceLastInput: TimeInterval {
        CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: Self.anyInput)
    }

    public func requestAuthorization() {
        AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    }

    public func nudge() {
        guard let origin = CGEvent(source: nil)?.location else { return }
        let source = CGEventSource(stateID: .hidSystemState)
        for point in [CGPoint(x: origin.x + 1, y: origin.y), origin] {
            CGEvent(mouseEventSource: source, mouseType: .mouseMoved, mouseCursorPosition: point, mouseButton: .left)?
                .post(tap: .cghidEventTap)
        }
    }
}
