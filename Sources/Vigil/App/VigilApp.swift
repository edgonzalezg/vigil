import SwiftUI

@main
struct VigilApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        MenuBarExtra {
            PanelView()
                .environment(model.engine)
        } label: {
            StatusGlyph(state: model.engine.state)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environment(model.engine)
                .environment(model)
        }
    }
}
