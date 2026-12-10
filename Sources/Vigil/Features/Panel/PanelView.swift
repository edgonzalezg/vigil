import SwiftUI
import VigilApplication
import VigilDomain

enum PanelTab: String, CaseIterable, Identifiable {
    case awake, status, auto
    var id: Self { self }

    var title: String {
        switch self {
        case .awake: "Awake"
        case .status: "Status"
        case .auto: "Auto"
        }
    }

    var symbol: String {
        switch self {
        case .awake: "eye"
        case .status: "bubble.left"
        case .auto: "clock"
        }
    }
}

struct PanelView: View {
    @Environment(VigilEngine.self) private var engine
    @Environment(\.openSettings) private var openSettings
    @AppStorage("panel.tab") private var tab: PanelTab = .awake

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                LampButton(isOn: engine.state.isAwake, action: engine.toggle)
                StatusHeadline(state: engine.state, clock: engine.clock)
            }

            LiquidSegmentedControl(items: PanelTab.allCases, selection: $tab) { tab, selected in
                Label(tab.title, systemImage: tab.symbol)
                    .font(.callout.weight(selected ? .semibold : .regular))
            }

            Group {
                switch tab {
                case .awake: AwakeTab()
                case .status: StatusTab()
                case .auto: AutoTab()
                }
            }
            .transition(.opacity)

            GlassEffectContainer(spacing: 8) {
                HStack {
                    Button("Settings", systemImage: "gearshape") {
                        NSApp.activate()
                        openSettings()
                    }
                    .labelStyle(.iconOnly)
                    .keyboardShortcut(",")
                    Spacer()
                    Text("⌃⌥⌘V to toggle").font(.caption).foregroundStyle(.tertiary)
                    Spacer()
                    Button("Quit Vigil", systemImage: "power") { NSApp.terminate(nil) }
                        .labelStyle(.iconOnly)
                        .keyboardShortcut("q")
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.large)
            }
        }
        .padding(16)
        .frame(width: Tokens.panelWidth)
    }
}

private struct AwakeTab: View {
    @Environment(VigilEngine.self) private var engine

    var body: some View {
        @Bindable var engine = engine
        let isOn = engine.state.manualDeadline != nil
        VStack(alignment: .leading, spacing: 12) {
            Text(isOn ? "Staying awake for" : "Pick how long to stay awake")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.leading, 4)

            LiquidSegmentedControl(items: engine.settings.panelDurations, selection: choice) { duration, selected in
                Text(duration.label)
                    .font(.callout.weight(selected ? .semibold : .regular))
                    .monospacedDigit()
                    .help(duration.title)
            }

            RowGroup {
                if engine.settings.lastDuration == .untilTime {
                    SettingRow(symbol: "clock", title: "Until", detail: "Rolls to tomorrow if the time has passed") {
                        DatePicker("Until", selection: untilBinding, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                }
                if isOn, let remaining = engine.remaining() {
                    SettingRow(
                        symbol: "hourglass",
                        title: "Ends at \(engine.clock.addingTimeInterval(remaining).formatted(date: .omitted, time: .shortened))",
                        detail: "Add more time without starting over"
                    ) {
                        Button("+\(engine.settings.extendMinutes) min") {
                            engine.extend(byMinutes: engine.settings.extendMinutes)
                        }
                        .buttonStyle(.glass)
                    }
                }
                SettingRow(symbol: "display", title: "Keep display on", detail: "When off, only the screen sleeps", isOn: $engine.settings.keepDisplayAwake)
            }
        }
    }

    /// Picking a duration also turns Vigil on: one action, no separate start button.
    private var choice: Binding<AwakeDuration> {
        Binding { engine.settings.lastDuration } set: { engine.start($0) }
    }

    private var untilBinding: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: engine.settings.untilMinute / 60, minute: engine.settings.untilMinute % 60, second: 0, of: .now) ?? .now
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            engine.settings.untilMinute = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
            if engine.state.manualDeadline != nil { engine.start(.untilTime) }
        }
    }
}

private struct StatusTab: View {
    @Environment(VigilEngine.self) private var engine
    private let intervals = [30, 60, 120, 240]

    var body: some View {
        @Bindable var engine = engine
        RowGroup {
            SettingRow(symbol: "bubble.left", title: "Stay Available", detail: detail, isOn: $engine.settings.presenceEnabled)
            if engine.settings.presenceEnabled, !engine.presenceAuthorized {
                SettingRow(symbol: "hand.raised", title: "Accessibility", detail: "Needed to nudge the pointer") {
                    Button("Allow", action: engine.requestPresenceAuthorization)
                        .buttonStyle(.glass)
                }
            }
            SettingRow(symbol: "timer", title: "Nudge after", detail: "Idle time before the pointer moves") {
                Picker("Nudge after", selection: $engine.settings.presenceIdleSeconds) {
                    ForEach(intervals, id: \.self) { Text($0 < 60 ? "\($0) s" : "\($0 / 60) min").tag($0) }
                }
                .labelsHidden()
                .fixedSize()
            }
        }
    }

    private var detail: String {
        guard engine.settings.presenceEnabled else { return "Teams and Slack may show Away" }
        return engine.state.presenceActive ? "Teams and Slack stay green" : "Runs while Vigil is on"
    }
}

private struct AutoTab: View {
    @Environment(VigilEngine.self) private var engine

    var body: some View {
        @Bindable var engine = engine
        RowGroup {
            SettingRow(
                symbol: "app.badge.checkmark",
                title: "While apps are open",
                detail: engine.settings.appRules.isEmpty ? "No apps chosen" : ListFormatter.localizedString(byJoining: engine.settings.appRules.map(\.name)),
                isOn: $engine.settings.appRulesEnabled
            )
            SettingRow(
                symbol: "calendar",
                title: "Work hours",
                detail: Formatting.schedule(engine.settings.schedule),
                isOn: $engine.settings.scheduleEnabled
            )
        }
    }
}

private struct StatusHeadline: View {
    let state: AwakeState
    let clock: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(state.isAwake ? "Awake" : "Off")
                .font(.title3.weight(.semibold))
            Text(detail)
                .font(.callout)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .lineLimit(2)
                .contentTransition(.numericText(countsDown: true))
        }
        .animation(.smooth, value: detail)
    }

    private var detail: String {
        guard let reason = state.reasons.first else { return "Click the eye or pick a duration" }
        switch reason {
        case .manual(let until?): return "\(Formatting.countdown(until.timeIntervalSince(clock))) left"
        case .manual(nil): return "Until you turn it off"
        case .app(let name): return "While \(name) is open"
        case .schedule: return "During work hours"
        }
    }
}
