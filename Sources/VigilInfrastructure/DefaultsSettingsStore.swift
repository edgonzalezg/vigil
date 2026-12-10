import Foundation
import VigilDomain

public final class DefaultsSettingsStore: SettingsStore {
    private let defaults: UserDefaults
    private let key = "settings.v1"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public func load() -> VigilSettings {
        guard let data = defaults.data(forKey: key),
              let settings = try? JSONDecoder().decode(VigilSettings.self, from: data) else { return VigilSettings() }
        return settings
    }

    public func save(_ settings: VigilSettings) {
        defaults.set(try? JSONEncoder().encode(settings), forKey: key)
    }
}
