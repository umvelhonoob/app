import SwiftUI

/// Notificação flutuante no topo da imagem — equivalente ao `#toastMessage`
/// do app web original.
struct ToastView: View {
    let message: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(.caption2)
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
        .shadow(radius: 8)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}
