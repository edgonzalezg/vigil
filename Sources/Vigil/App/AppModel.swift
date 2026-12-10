import Foundation
import Observation
import VigilApplication
import VigilDomain
import VigilInfrastructure

/// Composition root: wires adapters into the engine and owns app-lifetime services.
@Observable
final class AppModel {
    let engine: VigilEngine
    private let loginItem: LoginItem = ServiceLoginItem()
    private let hotkey = GlobalHotkey()
    private var ticker: Task<Void, Never>?

    var launchAtLogin: Bool {
        didSet { try? loginItem.setEnabled(launchAtLogin) }
    }

    init() {
        engine = VigilEngine(
            sleepGuard: IOKitSleepGuard(),
            presence: EventPresenceKeeper(),
            apps: WorkspaceRunningApps(),
            store: DefaultsSettingsStore()
        )
        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: "didOfferLoginItem") {
            defaults.set(true, forKey: "didOfferLoginItem")
            try? loginItem.setEnabled(true)
        }
        launchAtLogin = loginItem.isEnabled
        ticker = Task { [engine] in
            while !Task.isCancelled {
                engine.tick()
                try? await Task.sleep(for: .seconds(1))
            }
        }
        syncHotkey()
        observeHotkeySetting()
    }

    private func syncHotkey() {
        engine.settings.hotkeyEnabled ? hotkey.register { [engine] in engine.toggle() } : hotkey.unregister()
    }

    private func observeHotkeySetting() {
        withObservationTracking { _ = engine.settings.hotkeyEnabled } onChange: { [weak self] in
            Task { @MainActor in
                self?.syncHotkey()
                self?.observeHotkeySetting()
            }
        }
    }
}
