import UIKit

/// Gera a foto de exemplo desenhada por código (mesma composição do
/// `loadSampleImage()` do app web original, que usava um `<canvas>`),
/// mostrada quando o app abre pela primeira vez, antes de escolher uma foto.
enum PlaceholderImage {
    static func generate() -> UIImage {
        let size = CGSize(width: 720, height: 1280)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { ctx in
            let cg = ctx.cgContext

            // Fundo em degradê (escada escura).
            let bgColors = [
                UIColor(red: 0x24 / 255, green: 0x2b / 255, blue: 0x35 / 255, alpha: 1).cgColor,
                UIColor(red: 0x16 / 255, green: 0x1a / 255, blue: 0x20 / 255, alpha: 1).cgColor,
                UIColor(red: 0x0d / 255, green: 0x10 / 255, blue: 0x14 / 255, alpha: 1).cgColor
            ]
            if let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: bgColors as CFArray,
                locations: [0, 0.5, 1]
            ) {
                cg.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: 0, y: 0),
                    end: CGPoint(x: size.width, y: size.height),
                    options: []
                )
            }

            // Divisória de parede.
            UIColor(red: 0x11 / 255, green: 0x15 / 255, blue: 0x1a / 255, alpha: 1).setFill()
            cg.fill(CGRect(x: 360, y: 0, width: 360, height: 1280))

            // Degraus.
            for i in 0..<6 {
                let color = i % 2 == 0
                    ? UIColor(red: 0x1b / 255, green: 0x20 / 255, blue: 0x28 / 255, alpha: 1)
                    : UIColor(red: 0x12 / 255, green: 0x16 / 255, blue: 0x1c / 255, alpha: 1)
                color.setFill()
                cg.fill(CGRect(x: 0, y: 850 + i * 70, width: 720, height: 70))
            }

            // Sujeito (cabeça).
            UIColor(red: 0xbd / 255, green: 0x88 / 255, blue: 0x65 / 255, alpha: 1).setFill()
            cg.fillEllipse(in: CGRect(x: 360 - 55, y: 420 - 75, width: 110, height: 150))

            // Vestido.
            UIColor(red: 0x14 / 255, green: 0x14 / 255, blue: 0x16 / 255, alpha: 1).setFill()
            cg.fillEllipse(in: CGRect(x: 360 - 110, y: 680 - 180, width: 220, height: 360))

            // Flores coloridas.
            let flowerColors: [UIColor] = [
                UIColor(red: 0xea / 255, green: 0x58 / 255, blue: 0x0c / 255, alpha: 1),
                UIColor(red: 0xdc / 255, green: 0x26 / 255, blue: 0x26 / 255, alpha: 1),
                UIColor(red: 0xea / 255, green: 0xb3 / 255, blue: 0x08 / 255, alpha: 1),
                UIColor(red: 0x16 / 255, green: 0xa3 / 255, blue: 0x4a / 255, alpha: 1),
                UIColor(red: 0xc0 / 255, green: 0x84 / 255, blue: 0xfc / 255, alpha: 1)
            ]
            for i in 0..<6 {
                flowerColors[i % flowerColors.count].setFill()
                let x = 310 + i * 18
                cg.fillEllipse(in: CGRect(x: x - 16, y: 520 - 16, width: 32, height: 32))
            }
        }
    }
}
