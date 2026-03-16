import UIKit

struct NavigationBarAppearance {

    static func apply(to navigationBar: UINavigationBar) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()

        // Steel blue gradient background with diagonal gloss stripe (#3b6d9c to #2b5278)
        let gradientImage = createGradientWithGloss(
            size: CGSize(width: UIScreen.main.bounds.width, height: 64),
            colors: [
                SkeuomorphicTheme.navBarTop,
                SkeuomorphicTheme.navBarBottom
            ]
        )
        appearance.backgroundImage = gradientImage
        appearance.backgroundColor = SkeuomorphicTheme.navBarBottom

        // White title text with embossed shadow
        let shadow = NSShadow()
        shadow.shadowColor = UIColor.black.withAlphaComponent(0.5)
        shadow.shadowOffset = CGSize(width: 0, height: -1)
        shadow.shadowBlurRadius = 0

        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 20),
            .shadow: shadow
        ]

        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 34),
            .shadow: shadow
        ]

        // 1px darker line at bottom + subtle highlight
        let bottomImage = createDoubleLineImage(
            size: CGSize(width: 1, height: 2),
            darkColor: UIColor.black.withAlphaComponent(0.3),
            lightColor: UIColor.white.withAlphaComponent(0.08)
        )
        appearance.shadowImage = bottomImage
        appearance.shadowColor = nil

        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.compactAppearance = appearance

        navigationBar.isTranslucent = false
        navigationBar.tintColor = .white
        navigationBar.barTintColor = SkeuomorphicTheme.navBarBottom

        // Custom back button
        let backImage = UIImage(systemName: "chevron.left")?
            .withConfiguration(UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold))
        appearance.setBackIndicatorImage(backImage, transitionMaskImage: backImage)
    }

    /// Creates a gradient image with the characteristic 2012 Instagram diagonal light/gloss stripe
    private static func createGradientWithGloss(size: CGSize, colors: [UIColor]) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            let cgContext = context.cgContext
            let colorSpace = CGColorSpaceCreateDeviceRGB()

            // Draw base gradient
            let cgColors = colors.map { $0.cgColor } as CFArray
            guard let gradient = CGGradient(
                colorsSpace: colorSpace,
                colors: cgColors,
                locations: [0.0, 1.0]
            ) else { return }

            cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: size.width / 2, y: 0),
                end: CGPoint(x: size.width / 2, y: size.height),
                options: []
            )

            // Draw diagonal gloss stripe - the 2012 Instagram signature look
            // A subtle white-to-transparent diagonal band across the nav bar
            cgContext.saveGState()

            let glossPath = UIBezierPath()
            let stripeWidth: CGFloat = size.width * 0.35
            let startX: CGFloat = size.width * 0.15
            glossPath.move(to: CGPoint(x: startX, y: 0))
            glossPath.addLine(to: CGPoint(x: startX + stripeWidth, y: 0))
            glossPath.addLine(to: CGPoint(x: startX + stripeWidth - size.height * 0.8, y: size.height))
            glossPath.addLine(to: CGPoint(x: startX - size.height * 0.8, y: size.height))
            glossPath.close()

            cgContext.addPath(glossPath.cgPath)
            cgContext.clip()

            // Draw a subtle white gradient inside the stripe
            let glossColors = [
                UIColor.white.withAlphaComponent(0.12).cgColor,
                UIColor.white.withAlphaComponent(0.04).cgColor
            ] as CFArray
            guard let glossGradient = CGGradient(
                colorsSpace: colorSpace,
                colors: glossColors,
                locations: [0.0, 1.0]
            ) else {
                cgContext.restoreGState()
                return
            }

            cgContext.drawLinearGradient(
                glossGradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 0, y: size.height),
                options: []
            )

            cgContext.restoreGState()

            // Top edge highlight line (1px)
            cgContext.setStrokeColor(UIColor.white.withAlphaComponent(0.15).cgColor)
            cgContext.setLineWidth(1.0)
            cgContext.move(to: CGPoint(x: 0, y: 0.5))
            cgContext.addLine(to: CGPoint(x: size.width, y: 0.5))
            cgContext.strokePath()
        }
    }

    private static func createDoubleLineImage(size: CGSize, darkColor: UIColor, lightColor: UIColor) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            darkColor.setFill()
            context.fill(CGRect(x: 0, y: 0, width: size.width, height: 1))
            lightColor.setFill()
            context.fill(CGRect(x: 0, y: 1, width: size.width, height: 1))
        }
    }
}
