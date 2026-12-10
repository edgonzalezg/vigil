import AppKit
import SwiftUI
import VigilApplication
import VigilDomain

struct SettingsView: View {
    var body: some View {
        TabView {
            Tab("General", systemImage: "gearshape") { GeneralPane() }
            Tab("Durations", systemImage: "hourglass") { DurationsPane() }
            Tab("Presence", systemImage: "bubble.left.and.text.bubble.right") { PresencePane() }
            Tab("App rules", systemImage: "app.badge.checkmark") { AppRulesPane() }
            Tab("Work hours", systemImage: "calendar.badge.clock") { SchedulePane() }
        }
        .frame(width: 480)
        .frame(minHeight: 320)
    }
}

private struct GeneralPane: View {
    @Environment(VigilEngine.self) private var engine
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var engine = engine
        @Bindable var model = model
        Form {
            Toggle("Keep the display on", isOn: $engine.settings.keepDisplayAwake)
            Text("Off keeps the Mac running but lets the screen go dark.")
                .font(.caption).foregroundStyle(.secondary)
            Toggle("Open at login", isOn: $model.launchAtLogin)
            Toggle("Toggle with ⌃⌥⌘V", isOn: $engine.settings.hotkeyEnabled)
        }
        .formStyle(.grouped)
    }
}

private struct DurationsPane: View {
    @Environment(VigilEngine.self) private var engine
    private let maxShown = 4
    private let extendChoices = [5, 10, 15, 30, 60]

    var body: some View {
        @Bindable var engine = engine
        Form {
            Section {
                ForEach(AwakeDuration.choices, id: \.self) { minutes in
                    Toggle(AwakeDuration.spoken(minutes), isOn: presetBinding(minutes))
                        .disabled(!engine.settings.durationPresets.contains(minutes) && engine.settings.durationPresets.count >= maxShown)
                }
            } header: {
                Text("Shown in the panel")
            } footer: {
                Text("Pick up to \(maxShown). “∞” and “Until” are always there.")
                    .foregroundStyle(.secondary)
            }
            Section {
                Picker("“+” button adds", selection: $engine.settings.extendMinutes) {
                    ForEach(extendChoices, id: \.self) { Text(AwakeDuration.spoken($0)).tag($0) }
                }
                Picker("Shortcut ⌃⌥⌘V starts", selection: $engine.settings.lastDuration) {
                    ForEach(engine.settings.panelDurations) { Text($0.title).tag($0) }
                }
            } footer: {
                Text("The shortcut and the eye button reuse the last duration you picked.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }

    private func presetBinding(_ minutes: Int) -> Binding<Bool> {
        Binding {
            engine.settings.durationPresets.contains(minutes)
        } set: { on in
            if on {
                engine.settings.durationPresets.append(minutes)
            } else if engine.settings.durationPresets.count > 1 {
                engine.settings.durationPresets.removeAll { $0 == minutes }
            }
        }
    }
}

private struct PresencePane: View {
    @Environment(VigilEngine.self) private var engine
    private let intervals = [30, 60, 120, 240]

    var body: some View {
        @Bindable var engine = engine
        Form {
            Toggle("Keep chat apps Available", isOn: $engine.settings.presenceEnabled)
            Picker("Nudge after idle for", selection: $engine.settings.presenceIdleSeconds) {
                ForEach(intervals, id: \.self) { seconds in
                    Text(seconds < 60 ? "\(seconds) seconds" : "\(seconds / 60) min").tag(seconds)
                }
            }
            LabeledContent("Accessibility") {
                if engine.presenceAuthorized {
                    Label("Allowed", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                } else {
                    Button("Allow…", action: engine.requestPresenceAuthorization)
                }
            }
            Text("Teams, Slack and Zoom mark you Away when the Mac sees no input. While Vigil is on, it moves the pointer one pixel and back after the idle time above. macOS only allows this with Accessibility access.")
                .font(.caption).foregroundStyle(.secondary)
        }
        .formStyle(.grouped)
    }
}

private struct AppRulesPane: View {
    @Environment(VigilEngine.self) private var engine

    var body: some View {
        @Bindable var engine = engine
        Form {
            Toggle("Stay awake while these apps are open", isOn: $engine.settings.appRulesEnabled)
            Section {
                if engine.settings.appRules.isEmpty {
                    Text("No apps yet").foregroundStyle(.secondary)
                }
                ForEach(engine.settings.appRules) { rule in
                    HStack {
                        Text(rule.name)
                        Spacer()
                        Button("Remove", systemImage: "minus.circle") {
                            engine.settings.appRules.removeAll { $0.id == rule.id }
                        }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.borderless)
                    }
                }
            } footer: {
                Menu("Add a running app") {
                    ForEach(candidates, id: \.bundleID) { rule in
                        Button(rule.name) { engine.settings.appRules.append(rule) }
                    }
                }
                .fixedSize()
            }
        }
        .formStyle(.grouped)
    }

    private var candidates: [AppRule] {
        let taken = Set(engine.settings.appRules.map(\.bundleID))
        return NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular }
            .compactMap { app in
                guard let id = app.bundleIdentifier, id != Bundle.main.bundleIdentifier, !taken.contains(id) else { return nil }
                return AppRule(bundleID: id, name: app.localizedName ?? id)
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}

private struct SchedulePane: View {
    @Environment(VigilEngine.self) private var engine

    var body: some View {
        @Bindable var engine = engine
        Form {
            Toggle("Stay awake during work hours", isOn: $engine.settings.scheduleEnabled)
            LabeledContent("Days") {
                HStack(spacing: 4) {
                    ForEach(weekdayOrder, id: \.self) { day in
                        Toggle(Calendar.current.veryShortWeekdaySymbols[day - 1], isOn: dayBinding(day))
                            .toggleStyle(.button)
                            .accessibilityLabel(Calendar.current.weekdaySymbols[day - 1])
                    }
                }
            }
            DatePicker("From", selection: minuteBinding(\.startMinute), displayedComponents: .hourAndMinute)
            DatePicker("To", selection: minuteBinding(\.endMinute), displayedComponents: .hourAndMinute)
        }
        .formStyle(.grouped)
    }

    private func dayBinding(_ day: Int) -> Binding<Bool> {
        Binding {
            engine.settings.schedule.weekdays.contains(day)
        } set: { on in
            if on { engine.settings.schedule.weekdays.insert(day) } else { engine.settings.schedule.weekdays.remove(day) }
        }
    }

    private var weekdayOrder: [Int] {
        let first = Calendar.current.firstWeekday
        return (0..<7).map { (first - 1 + $0) % 7 + 1 }
    }

    private func minuteBinding(_ key: WritableKeyPath<WorkSchedule, Int>) -> Binding<Date> {
        Binding {
            Calendar.current.startOfDay(for: .now).addingTimeInterval(TimeInterval(engine.settings.schedule[keyPath: key] * 60))
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            engine.settings.schedule[keyPath: key] = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        }
    }
}
