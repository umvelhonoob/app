import SwiftUI

/// Overlay de carregamento mostrado durante a chamada à API —
/// equivalente ao `#loadingOverlay` do app web original.
struct LoadingOverlayView: View {
    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color.orange.opacity(0.2), lineWidth: 4)
                    .frame(width: 70, height: 70)
                Circle()
                    .trim(from: 0, to: 0.25)
                    .stroke(Color.orange, lineWidth: 4)
                    .frame(width: 70, height: 70)
                    .rotationEffect(.degrees(isAnimating ? 360 : 0))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isAnimating)
                Image(systemName: "bolt.fill")
                    .font(.title2)
                    .foregroundStyle(.orange)
            }
            Text("Processando Efeito Paparazzi...")
                .font(.subheadline).bold()
                .foregroundStyle(.white)
            Text("Enviando parâmetros personalizados para o Gemini.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .onAppear { isAnimating = true }
    }
}
