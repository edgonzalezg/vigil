import SwiftUI

struct SettingRow<Trailing: View>: View {
    let symbol: String
    let title: String
    let detail: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .foregroundStyle(.secondary)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                Text(detail).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
            Spacer(minLength: 8)
            trailing()
        }
        .padding(.vertical, 8)
    }
}

extension SettingRow where Trailing == Toggle<EmptyView> {
    init(symbol: String, title: String, detail: String, isOn: Binding<Bool>) {
        self.init(symbol: symbol, title: title, detail: detail) {
            Toggle(isOn: isOn) { EmptyView() }
        }
    }
}

/// Quiet grouped surface for rows; glass stays on controls.
struct RowGroup<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content()) { rows in
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    if index > 0 { Divider().padding(.leading, 32) }
                    row
                }
            }
        }
        .toggleStyle(.switch)
        .controlSize(.small)
        .padding(.horizontal, 12)
        .background(.primary.opacity(0.05), in: .rect(cornerRadius: 14))
    }
}
