import UIKit

enum GeminiServiceError: LocalizedError {
    case missingImage
    case invalidResponse
    case noImageReturned

    var errorDescription: String? {
        switch self {
        case .missingImage:
            return "Selecione uma foto primeiro."
        case .invalidResponse:
            return "Erro na comunicação com a IA Gemini. Tente novamente."
        case .noImageReturned:
            return "A resposta não retornou uma imagem gerada. Tente com outra foto."
        }
    }
}

/// Chamada à API do Gemini para gerar a imagem com efeito, porte direto de
/// `callGeminiPaparazziAI()` do app web original (mesmo endpoint, mesmo payload,
/// mesma lógica de retry com backoff exponencial).
enum GeminiImageService {

    private struct RequestBody: Encodable {
        struct Content: Encodable {
            struct Part: Encodable {
                var text: String?
                var inlineData: InlineData?

                struct InlineData: Encodable {
                    let mimeType: String
                    let data: String
                }
            }
            let role: String
            let parts: [Part]
        }
        struct GenerationConfig: Encodable {
            let responseModalities: [String]
        }
        let contents: [Content]
        let generationConfig: GenerationConfig
    }

    private struct ResponseBody: Decodable {
        struct Candidate: Decodable {
            struct Content: Decodable {
                struct Part: Decodable {
                    struct InlineData: Decodable {
                        let mimeType: String
                        let data: String
                    }
                    var inlineData: InlineData?
                    var text: String?
                }
                let parts: [Part]?
            }
            let content: Content?
        }
        let candidates: [Candidate]?
    }

    static func generate(prompt: String, image: UIImage, mimeType: String = "image/jpeg") async throws -> UIImage {
        guard let imageData = image.jpegData(compressionQuality: 0.92) else {
            throw GeminiServiceError.missingImage
        }
        let base64 = imageData.base64EncodedString()

        let body = RequestBody(
            contents: [
                .init(role: "user", parts: [
                    .init(text: prompt, inlineData: nil),
                    .init(text: nil, inlineData: .init(mimeType: mimeType, data: base64))
                ])
            ],
            generationConfig: .init(responseModalities: ["TEXT", "IMAGE"])
        )

        var components = URLComponents(
            string: "https://generativelanguage.googleapis.com/v1beta/models/\(AppConfig.geminiModel):generateContent"
        )
        components?.queryItems = [URLQueryItem(name: "key", value: AppConfig.geminiAPIKey)]

        guard let url = components?.url else {
            throw GeminiServiceError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        var responseData: Data?
        var statusOK = false
        var delayNs: UInt64 = 1_000_000_000 // 1s, dobra a cada tentativa

        // Retry loop com backoff exponencial (3 tentativas), igual ao app original.
        for attempt in 0..<3 {
            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                if let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) {
                    responseData = data
                    statusOK = true
                    break
                }
            } catch {
                // Falha de rede: tenta novamente após o delay.
            }
            if attempt < 2 {
                try? await Task.sleep(nanoseconds: delayNs)
                delayNs *= 2
            }
        }

        guard statusOK, let data = responseData else {
            throw GeminiServiceError.invalidResponse
        }

        let decoded = try JSONDecoder().decode(ResponseBody.self, from: data)
        let parts = decoded.candidates?.first?.content?.parts ?? []

        guard let imagePart = parts.first(where: { $0.inlineData != nil }),
              let inline = imagePart.inlineData,
              let imgData = Data(base64Encoded: inline.data),
              let uiImage = UIImage(data: imgData) else {
            throw GeminiServiceError.noImageReturned
        }

        return uiImage
    }
}
