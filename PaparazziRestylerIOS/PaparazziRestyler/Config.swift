import Foundation

/// Configurações do app, incluindo a chave da API do Gemini.
enum AppConfig {

    // TODO: Cole aqui a sua chave de API do Gemini (gerada no Google AI Studio:
    // https://aistudio.google.com/app/apikey).
    //
    // ATENÇÃO: manter a chave fixa aqui é simples, mas NÃO é seguro para publicar
    // este app na App Store — qualquer pessoa pode extrair essa string de dentro
    // do binário (.ipa) com ferramentas comuns. Para uso pessoal, testes no seu
    // próprio iPhone, ou para distribuir só via TestFlight para pessoas de confiança,
    // isso é aceitável. Para uma publicação pública, o ideal é mover essa chamada
    // para um backend seu (ex.: uma Cloud Function) que guarda a chave no servidor.
    static let geminiAPIKey = "AIzaSyC9zAFx7uKH14G1wDNJmSPyP_VK7Xea9k4"

    /// Nome do modelo Gemini usado no app original (HTML). Troque se você tiver
    /// acesso a outro nome de modelo de geração de imagem.
    static let geminiModel = "gemini-3.1-flash-image"
}
