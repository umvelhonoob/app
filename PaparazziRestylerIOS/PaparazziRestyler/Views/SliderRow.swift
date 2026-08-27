import SwiftUI

/// Uma linha de slider com ícone, título, valor percentual e descrição —
/// equivalente a cada bloco `<div class="space-y-1 bg-slate-950/40 ...">`
/// do painel de parâmetros original.
struct SliderRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    @Binding var value: Double
    let description: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label {
                    Text(title)
                        .font(.caption)
                        .foregroundStyle(.primary)
                } icon: {
                    Image(systemName: icon)
                        .foregroundStyle(iconColor)
                }
                Spacer()
                Text("\(Int(value.rounded()))%")
                    .font(.system(.caption, design: .monospaced))
                    .fontWeight(.bold)
                    .foregroundStyle(.orange)
            }
            Slider(value: $value, in: 0...100, step: 1)
                .tint(.orange)
            Text(description)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
        .padding(10)
        .background(Color.black.opacity(0.25))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
