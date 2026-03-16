import UIKit

struct SkeuomorphicTheme {

    // MARK: - 2012 Instagram Color Palette

    // Navigation bar: steel blue gradient
    static let navBarTop = UIColor(red: 0.231, green: 0.427, blue: 0.612, alpha: 1.0)       // #3b6d9c
    static let navBarBottom = UIColor(red: 0.169, green: 0.322, blue: 0.471, alpha: 1.0)     // #2b5278

    // Tab bar: dark charcoal/steel gradient (NOT blue!)
    static let tabBarTop = UIColor(red: 0.169, green: 0.208, blue: 0.251, alpha: 1.0)        // #2b3540
    static let tabBarBottom = UIColor(red: 0.110, green: 0.145, blue: 0.188, alpha: 1.0)     // #1c2530
    static let tabBarIconSelected = UIColor.white
    static let tabBarIconNormal = UIColor(red: 0.420, green: 0.490, blue: 0.553, alpha: 1.0) // #6b7d8d
    static let tabBarHighlightLine = UIColor(red: 0.250, green: 0.290, blue: 0.340, alpha: 0.8)

    // Accent / buttons
    static let accentBlue = UIColor(red: 0.220, green: 0.596, blue: 0.941, alpha: 1.0)       // #3897f0
    static let followButtonTop = UIColor(red: 0.310, green: 0.545, blue: 0.780, alpha: 1.0)   // #4f8bc7
    static let followButtonBottom = UIColor(red: 0.200, green: 0.400, blue: 0.620, alpha: 1.0)// #33669e

    // Content / Background
    static let contentWhite = UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
    static let contentCream = UIColor(red: 0.976, green: 0.969, blue: 0.957, alpha: 1.0)      // #f9f7f4
    static let backgroundGray = UIColor(red: 0.925, green: 0.918, blue: 0.906, alpha: 1.0)    // #ecead7
    static let lightGrayBorder = UIColor(red: 0.800, green: 0.800, blue: 0.800, alpha: 1.0)   // #cccccc
    static let darkText = UIColor(red: 0.149, green: 0.149, blue: 0.149, alpha: 1.0)          // #262626
    static let grayText = UIColor(red: 0.557, green: 0.557, blue: 0.576, alpha: 1.0)          // #8e8e93
    static let linkBlue = UIColor(red: 0.000, green: 0.369, blue: 0.608, alpha: 1.0)          // #005e9b
    static let separatorColor = UIColor(red: 0.78, green: 0.78, blue: 0.80, alpha: 1.0)

    // Legacy aliases for code that references old names
    static let navBarDarkBlue = navBarBottom
    static let navBarMidBlue = navBarTop
    static let tabBarDarkBlue = tabBarBottom
    static let tabBarLightBlue = tabBarTop
    static let buttonGradientTop = followButtonTop
    static let buttonGradientBottom = followButtonBottom
    static let highlightLine = tabBarHighlightLine

    // MARK: - Corner Radii

    static let smallCornerRadius: CGFloat = 4.0
    static let mediumCornerRadius: CGFloat = 6.0
    static let largeCornerRadius: CGFloat = 10.0
    static let avatarCornerRadius: CGFloat = 4.0  // rounded rectangle, not circle

    // MARK: - Border Widths

    static let thinBorder: CGFloat = 0.5
    static let standardBorder: CGFloat = 1.0
    static let thickBorder: CGFloat = 2.0

    // MARK: - Shadow Configurations

    struct ShadowConfig {
        let color: UIColor
        let opacity: Float
        let offset: CGSize
        let radius: CGFloat
    }

    static let cardShadow = ShadowConfig(
        color: .black,
        opacity: 0.15,
        offset: CGSize(width: 0, height: 1),
        radius: 2.0
    )

    static let buttonShadow = ShadowConfig(
        color: .black,
        opacity: 0.3,
        offset: CGSize(width: 0, height: 2),
        radius: 3.0
    )

    static let subtleShadow = ShadowConfig(
        color: .black,
        opacity: 0.1,
        offset: CGSize(width: 0, height: 1),
        radius: 1.0
    )

    // MARK: - Gradient Helpers

    static func navBarGradientLayer(frame: CGRect) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.frame = frame
        gradient.colors = [
            navBarTop.cgColor,
            navBarBottom.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1.0)
        return gradient
    }

    static func tabBarGradientLayer(frame: CGRect) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.frame = frame
        gradient.colors = [
            tabBarTop.cgColor,
            tabBarBottom.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1.0)
        return gradient
    }

    static func buttonGradientLayer(frame: CGRect) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.frame = frame
        gradient.colors = [
            followButtonTop.cgColor,
            followButtonBottom.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1.0)
        gradient.cornerRadius = smallCornerRadius
        return gradient
    }

    static func glossGradientLayer(frame: CGRect) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.frame = CGRect(x: 0, y: 0, width: frame.width, height: frame.height * 0.5)
        gradient.colors = [
            UIColor.white.withAlphaComponent(0.25).cgColor,
            UIColor.white.withAlphaComponent(0.05).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1.0)
        return gradient
    }

    // MARK: - Inner Shadow Layer

    static func innerShadowLayer(
        frame: CGRect,
        color: UIColor = .black,
        opacity: Float = 0.3,
        radius: CGFloat = 3.0,
        offset: CGSize = CGSize(width: 0, height: 2)
    ) -> CALayer {
        let innerShadow = CALayer()
        innerShadow.frame = frame

        let path = UIBezierPath(rect: frame.insetBy(dx: -20, dy: -20))
        let innerPath = UIBezierPath(rect: frame).reversing()
        path.append(innerPath)

        innerShadow.shadowPath = path.cgPath
        innerShadow.masksToBounds = true
        innerShadow.shadowColor = color.cgColor
        innerShadow.shadowOffset = offset
        innerShadow.shadowOpacity = opacity
        innerShadow.shadowRadius = radius

        return innerShadow
    }

    // MARK: - Noise Texture Pattern

    static func noiseImage(size: CGSize = CGSize(width: 128, height: 128), opacity: CGFloat = 0.03) -> UIImage {
        let scale = UIScreen.main.scale
        let pixelWidth = Int(size.width * scale)
        let pixelHeight = Int(size.height * scale)

        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        guard let context = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return UIImage()
        }

        for y in 0..<pixelHeight {
            for x in 0..<pixelWidth {
                let gray = CGFloat.random(in: 0...1)
                let alpha = CGFloat.random(in: 0...opacity)
                context.setFillColor(UIColor(white: gray, alpha: alpha).cgColor)
                context.fill(CGRect(
                    x: CGFloat(x) / scale,
                    y: CGFloat(y) / scale,
                    width: 1.0 / scale,
                    height: 1.0 / scale
                ))
            }
        }

        let image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        return image
    }

    static func noisePattern(opacity: CGFloat = 0.03) -> UIColor {
        let img = noiseImage(opacity: opacity)
        return UIColor(patternImage: img)
    }

    // MARK: - Embossed Text Attributes

    static func embossedAttributes(
        font: UIFont,
        textColor: UIColor = .white
    ) -> [NSAttributedString.Key: Any] {
        let shadow = NSShadow()
        shadow.shadowColor = UIColor.black.withAlphaComponent(0.5)
        shadow.shadowOffset = CGSize(width: 0, height: -1)
        shadow.shadowBlurRadius = 0

        return [
            .font: font,
            .foregroundColor: textColor,
            .shadow: shadow
        ]
    }

    static func debossedAttributes(
        font: UIFont,
        textColor: UIColor = UIColor(white: 0.3, alpha: 1.0)
    ) -> [NSAttributedString.Key: Any] {
        let shadow = NSShadow()
        shadow.shadowColor = UIColor.white.withAlphaComponent(0.7)
        shadow.shadowOffset = CGSize(width: 0, height: 1)
        shadow.shadowBlurRadius = 0

        return [
            .font: font,
            .foregroundColor: textColor,
            .shadow: shadow
        ]
    }

    // MARK: - Bevel Effect

    static func applyBevel(to layer: CALayer) {
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.3
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 2.0

        layer.borderWidth = standardBorder
        layer.borderColor = UIColor(white: 0.0, alpha: 0.15).cgColor
    }

    static func applyShadow(_ config: ShadowConfig, to layer: CALayer) {
        layer.shadowColor = config.color.cgColor
        layer.shadowOpacity = config.opacity
        layer.shadowOffset = config.offset
        layer.shadowRadius = config.radius
        layer.masksToBounds = false
    }

    static func applyCardStyle(to view: UIView) {
        view.backgroundColor = contentWhite
        view.layer.cornerRadius = smallCornerRadius
        view.layer.borderWidth = thinBorder
        view.layer.borderColor = lightGrayBorder.cgColor
        applyShadow(cardShadow, to: view.layer)
    }
}
