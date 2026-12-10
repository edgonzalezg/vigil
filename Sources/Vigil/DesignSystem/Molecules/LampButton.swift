import SwiftUI

struct LampButton: View {
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isOn ? "eye.fill" : "eye.slash")
                .font(.system(size: 24, weight: .medium))
                .contentTransition(.symbolEffect(.replace))
                .foregroundStyle(isOn ? Tokens.onLit : .secondary)
                .frame(width: 60, height: 60)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .glassEffect(isOn ? .regular.tint(Tokens.lit).interactive() : .regular.interactive(), in: .circle)
        .animation(.smooth(duration: 0.3), value: isOn)
        .accessibilityLabel(isOn ? "Turn Vigil off" : "Turn Vigil on")
    }
}
