import SwiftUI

/// iOS 26 tab-bar style segments: the glass bubble lifts, follows the pointer, and snaps on release.
struct LiquidSegmentedControl<Value: Hashable, Content: View>: View {
    let items: [Value]
    @Binding var selection: Value
    @ViewBuilder let label: (Value, _ isSelected: Bool) -> Content

    @State private var width: CGFloat = 0
    @State private var dragX: CGFloat?
    private let inset: CGFloat = 3
    private let height: CGFloat = 32

    var body: some View {
        let segment = items.isEmpty || width == 0 ? 0 : (width - inset * 2) / CGFloat(items.count)
        let selectedIndex = items.firstIndex(of: selection) ?? 0
        let bubbleX = dragX ?? CGFloat(selectedIndex) * segment
        let hoverIndex = dragX.map { index(at: $0 + segment / 2, segment: segment) } ?? selectedIndex
        let lifted = dragX != nil

        GlassEffectContainer(spacing: 0) {
            ZStack(alignment: .leading) {
                Capsule()
                    .glassEffect(lifted ? .clear.interactive() : .regular.tint(Tokens.lit).interactive(), in: .capsule)
                    .frame(width: max(segment, 0), height: height)
                    .scaleEffect(lifted ? CGSize(width: 1.12, height: 1.28) : CGSize(width: 1, height: 1))
                    .offset(x: bubbleX)
                    .allowsHitTesting(false)

                HStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        let isSelected = index == hoverIndex
                        label(item, isSelected)
                            .foregroundStyle(isSelected && !lifted ? Tokens.onLit : (isSelected ? .primary : .secondary))
                            .frame(maxWidth: .infinity, minHeight: height)
                            .contentShape(.rect)
                            .accessibilityElement(children: .combine)
                            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
                            .accessibilityAction { selection = item }
                    }
                }
            }
            .padding(inset)
            .glassEffect(.regular, in: .capsule)
            .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
            .gesture(drag(segment: segment))
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.72), value: lifted)
        .animation(.spring(response: 0.38, dampingFraction: 0.8), value: selection)
    }

    private func drag(segment: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .onChanged { value in
                guard segment > 0, abs(value.translation.width) > 4 || dragX != nil else { return }
                let maxX = segment * CGFloat(items.count - 1)
                dragX = min(max(value.location.x - inset - segment / 2, 0), maxX)
            }
            .onEnded { value in
                guard segment > 0 else { return }
                let target = dragX.map { $0 + segment / 2 } ?? (value.location.x - inset)
                let picked = items[index(at: target, segment: segment)]
                withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) {
                    dragX = nil
                    selection = picked
                }
            }
    }

    private func index(at x: CGFloat, segment: CGFloat) -> Int {
        min(max(Int(x / segment), 0), items.count - 1)
    }
}
