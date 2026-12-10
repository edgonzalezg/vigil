import SwiftUI
import VigilDomain

/// Menu bar icon: open eye while awake, a dot when presence is also active.
struct StatusGlyph: View {
    let state: AwakeState

    var body: some View {
        Image(systemName: state.isAwake ? (state.presenceActive ? "eye.circle.fill" : "eye.fill") : "eye.slash")
            .accessibilityLabel(state.isAwake ? "Vigil, awake" : "Vigil, off")
    }
}
