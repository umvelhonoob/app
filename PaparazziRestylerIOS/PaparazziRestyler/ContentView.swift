import SwiftUI
import PhotosUI
import Photos

struct ContentView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var originalImage: UIImage = PlaceholderImage.generate()
    @State private var aiImage: UIImage?
    @State private var isShowingAI = false
    @State private var isLoading = false
    @State private var toast: String?
    @State private var params = EffectParameters.reference
    @State private var photosPickerItem: PhotosPickerItem?

    private var displayedImage: UIImage {
        isShowingAI ? (aiImage ?? originalImage) : originalImage
    }

    private var prompt: String { params.buildPrompt() }

    var body: some View {
        NavigationStack {
            Group {
                if horizontalSizeClass == .regular {
                    // iPad: imagem e painel lado a lado, como no app web original.
                    HStack(spacing: 0) {
                        imageArea
                        Divider()
                        controlsPanel
                            .frame(width: 420)
                    }
                } else {
                    // iPhone: imagem em cima, controles roláveis embaixo.
                    VStack(spacing: 0) {
                        imageArea
                            .frame(height: UIScreen.main.bounds.height * 0.42)
                        Divider()
                        controlsPanel
                    }
                }
            }
            .background(Color(red: 8 / 255, green: 11 / 255, blue: 17 / 255).ignoresSafeArea())
            .navigationTitle("Paparazzi 35mm AI Restyler")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    PhotosPicker(selection: $photosPickerItem, matching: .images) {
                        Image(systemName: "photo.badge.plus")
                    }

                    Button {
                        guard aiImage != nil else { return }
                        isShowingAI.toggle()
                    } label: {
                        Image(systemName: "eye")
                    }
                    .disabled(aiImage == nil)

                    Button {
                        saveToPhotos()
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                    }
                    .disabled(aiImage == nil)
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(.orange)
        .onChange(of: photosPickerItem) { _, newItem in
            Task { await loadPickedImage(newItem) }
        }
    }

    // MARK: - Área da imagem

    private var imageArea: some View {
        ZStack {
            Image(uiImage: displayedImage)
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding()
                .shadow(color: .black.opacity(0.6), radius: 30, y: 15)

            if isLoading {
                LoadingOverlayView()
                    .padding()
            }

            VStack {
                HStack {
                    statusBadge
                    Spacer()
                }
                if let toast {
                    ToastView(message: toast)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                Spacer()
            }
            .padding()
        }
    }

    private var statusBadge: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(isShowingAI ? Color.green : Color.orange)
                .frame(width: 8, height: 8)
            Text(isShowingAI ? "Modo: Restyle Paparazzi AI" : "Modo: Foto Original")
                .font(.caption2)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
    }

    // MARK: - Painel de controles

    private var controlsPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                presetsSection
                slidersSection
                promptSection
                generateButton
            }
            .padding()
        }
        .background(Color(red: 15 / 255, green: 23 / 255, blue: 42 / 255).opacity(0.5))
    }

    private var presetsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Presets Pré-configurados")
                .font(.caption).bold()
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                presetButton("Fórmula Exata", .reference)
                presetButton("Flash Suave", .soft)
                presetButton("Extremo 90s", .extreme)
            }
        }
    }

    private func presetButton(_ title: String, _ preset: EffectParameters) -> some View {
        Button {
            params = preset
        } label: {
            Text(title)
                .font(.caption2).bold()
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
        }
        .buttonStyle(.bordered)
        .tint(.orange)
    }

    private var slidersSection: some View {
        VStack(spacing: 12) {
            SliderRow(icon: "bolt.fill", iconColor: .yellow,
                      title: "Intensidade do Flash (High-Key)", value: $params.flash,
                      description: "Intensidade da luz de flash direto sobre o primeiro plano.")
            SliderRow(icon: "moon.fill", iconColor: .indigo,
                      title: "Escurecimento do Fundo (Falloff)", value: $params.falloff,
                      description: "Raciocínio da perda de luz em direção ao fundo escuro quente.")
            SliderRow(icon: "circle.lefthalf.filled", iconColor: .gray,
                      title: "Contraste de Flash", value: $params.contrast,
                      description: "Separação entre altas luzes do flash e sombras de fundo.")
            SliderRow(icon: "sparkles", iconColor: .pink,
                      title: "Base Leve na Pele (Sheer)", value: $params.foundation,
                      description: "Uniformiza a pele com tom natural sem perder a textura original.")
            SliderRow(icon: "sun.max.fill", iconColor: .orange,
                      title: "Tons Pêssego Suaves", value: $params.peach,
                      description: "Tonalidade quente pêssego sobre a iluminação do flash.")
            SliderRow(icon: "drop.fill", iconColor: .cyan,
                      title: "Toque Azul Analógico", value: $params.blue,
                      description: "Equilíbrio de tons azuis suaves nos meios-tons de filme.")
            SliderRow(icon: "leaf.fill", iconColor: .green,
                      title: "Sombras Verde-Oliva Quentes", value: $params.olive,
                      description: "Matiz verde-oliva característico nas áreas de sombra escura.")
            SliderRow(icon: "paintpalette.fill", iconColor: .pink,
                      title: "Saturação Viva sem Brilho (Matte)", value: $params.saturation,
                      description: "Saturação das cores do vestido e roupas sem aspecto oleoso.")
            SliderRow(icon: "square.grid.3x3.fill", iconColor: .purple,
                      title: "Grão de Filme Analógico 35mm", value: $params.grain,
                      description: "Nível de textura de grão de filme e ruído fotoquímico.")
            SliderRow(icon: "circle.dashed", iconColor: .orange,
                      title: "Vinheta de Borda Escura (Vignette)", value: $params.vignette,
                      description: "Escurecimento concentrado nos cantos e bordas da lente.")
        }
    }

    private var promptSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Prompt Construído Automaticamente")
                .font(.caption).bold()
                .foregroundStyle(.secondary)
            Text(prompt)
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(.secondary)
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.black.opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    private var generateButton: some View {
        Button {
            Task { await generateEffect() }
        } label: {
            HStack {
                Image(systemName: "wand.and.stars")
                Text("Gerar Efeito com esses Parâmetros")
                    .font(.caption).bold()
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
        .buttonStyle(.borderedProminent)
        .tint(.orange)
        .disabled(isLoading)
    }

    // MARK: - Ações

    private func loadPickedImage(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let data = try? await item.loadTransferable(type: Data.self),
           let uiImage = UIImage(data: data) {
            originalImage = uiImage
            aiImage = nil
            isShowingAI = false
            showToast("Nova foto carregada com sucesso!")
        } else {
            showToast("Erro ao carregar a imagem. Tente outro arquivo.")
        }
    }

    private func generateEffect() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await GeminiImageService.generate(prompt: prompt, image: originalImage)
            aiImage = result
            isShowingAI = true
            showToast("Efeito Paparazzi AI gerado com sucesso!")
        } catch {
            showToast("Erro ao gerar efeito: \(error.localizedDescription)")
        }
    }

    private func saveToPhotos() {
        let imageToSave = displayedImage
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async { showToast("Permissão para salvar fotos negada.") }
                return
            }
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: imageToSave)
            } completionHandler: { success, _ in
                DispatchQueue.main.async {
                    showToast(success ? "Foto salva no rolo da câmera!" : "Erro ao salvar a foto.")
                }
            }
        }
    }

    private func showToast(_ message: String) {
        withAnimation { toast = message }
        Task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            if toast == message {
                withAnimation { toast = nil }
            }
        }
    }
}

#Preview {
    ContentView()
}
