import Foundation

/// Os 10 parâmetros do efeito de foto de paparazzi, e a lógica que monta
/// o prompt em texto enviado ao Gemini — porte direto de `buildPromptFromSliders()`
/// e `applyPreset()` do app web original.
struct EffectParameters: Equatable {
    var flash: Double = 85
    var falloff: Double = 80
    var contrast: Double = 75
    var foundation: Double = 70
    var peach: Double = 65
    var blue: Double = 50
    var olive: Double = 75
    var saturation: Double = 80
    var grain: Double = 60
    var vignette: Double = 75

    /// Preset "Fórmula Exata" — valores de referência originais.
    static let reference = EffectParameters()

    /// Preset "Flash Suave".
    static let soft = EffectParameters(
        flash: 50, falloff: 45, contrast: 40, foundation: 50,
        peach: 40, blue: 30, olive: 40, saturation: 50,
        grain: 35, vignette: 35
    )

    /// Preset "Extremo 90s".
    static let extreme = EffectParameters(
        flash: 100, falloff: 95, contrast: 90, foundation: 85,
        peach: 85, blue: 70, olive: 90, saturation: 95,
        grain: 85, vignette: 95
    )

    private func intVal(_ v: Double) -> Int { Int(v.rounded()) }

    /// Monta o prompt em inglês enviado ao Gemini, seguindo exatamente as
    /// mesmas regras qualitativas do app web original.
    func buildPrompt() -> String {
        let contrastI = intVal(contrast)
        let peachI = intVal(peach)
        let blueI = intVal(blue)
        let oliveI = intVal(olive)
        let saturationI = intVal(saturation)
        let grainI = intVal(grain)
        let vignetteI = intVal(vignette)

        let flashDesc: String
        if flash > 75 {
            flashDesc = "high-key lighting with a strong direct flash and intense contrast. Bright, slightly blown-out flash-lit foreground"
        } else if flash > 35 {
            flashDesc = "direct camera flash lighting with bright foreground"
        } else {
            flashDesc = "subtle direct flash fill light"
        }

        let falloffDesc: String
        if falloff > 70 {
            falloffDesc = "the background falls off sharply into warm darkness"
        } else if falloff > 35 {
            falloffDesc = "the background drops into warm shadow tones"
        } else {
            falloffDesc = "slight background falloff"
        }

        let foundationDesc = foundation > 60
            ? "Apply a natural, sheer foundation to the face while preserving the original skin tone."
            : "Keep natural skin tone and texture intact."

        let colorDesc = "Add \(peachI)% gentle peach tones and \(blueI)% soft blue tones over the natural analog colors."
        let shadowDesc = "Use \(oliveI)% warm olive and green tones in the shadows."
        let satDesc = "Keep the foreground bright and \(saturationI)% oversaturated but not glossy, and the background warm and dark."
        let grainDesc = "analog film grain level \(grainI)%"
        let vignetteDesc = "heavy lens vignette level \(vignetteI)% darkening frame edges and corners"

        return """
        Keep the same background. Analog paparazzi photo. Restyle the source image into a candid celebrity paparazzi shot, taken at night with a harsh direct camera flash. Keep the same subject, outfit, and identity, and pose.

        Lighting: \(flashDesc); \(falloffDesc). Contrast level \(contrastI)%.
        \(foundationDesc) \(colorDesc) \(shadowDesc) \(satDesc)

        Effects: \(grainDesc), \(vignetteDesc).

        Do not add people that are not in the source image
        """
    }
}
