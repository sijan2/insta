import UIKit

// MARK: - Tab Icon Drawing

struct TabBarIconRenderer {

    static let iconSize = CGSize(width: 26, height: 26)
    static let cameraIconSize = CGSize(width: 30, height: 26)

    // MARK: - Home (filled house)

    static func homeIcon(color: UIColor) -> UIImage {
        let size = iconSize
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            color.setFill()
            color.setStroke()

            let path = UIBezierPath()
            // Roof peak
            path.move(to: CGPoint(x: size.width * 0.5, y: size.height * 0.04))
            // Roof right
            path.addLine(to: CGPoint(x: size.width * 0.95, y: size.height * 0.42))
            // Right wall top
            path.addLine(to: CGPoint(x: size.width * 0.82, y: size.height * 0.42))
            // Right wall bottom
            path.addLine(to: CGPoint(x: size.width * 0.82, y: size.height * 0.92))
            // Door right
            path.addLine(to: CGPoint(x: size.width * 0.60, y: size.height * 0.92))
            path.addLine(to: CGPoint(x: size.width * 0.60, y: size.height * 0.62))
            path.addLine(to: CGPoint(x: size.width * 0.40, y: size.height * 0.62))
            path.addLine(to: CGPoint(x: size.width * 0.40, y: size.height * 0.92))
            // Left wall bottom
            path.addLine(to: CGPoint(x: size.width * 0.18, y: size.height * 0.92))
            // Left wall top
            path.addLine(to: CGPoint(x: size.width * 0.18, y: size.height * 0.42))
            // Roof left
            path.addLine(to: CGPoint(x: size.width * 0.05, y: size.height * 0.42))
            path.close()
            path.fill()
        }.withRenderingMode(.alwaysOriginal)
    }

    // MARK: - Explore (8-pointed starburst / compass rose)

    static func starburstIcon(color: UIColor) -> UIImage {
        let size = iconSize
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            color.setFill()

            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outerRadius: CGFloat = size.width * 0.48
            let innerRadius: CGFloat = size.width * 0.22
            let points = 8

            let path = UIBezierPath()
            for i in 0..<(points * 2) {
                let angle = (CGFloat(i) * .pi / CGFloat(points)) - .pi / 2
                let radius = (i % 2 == 0) ? outerRadius : innerRadius
                let point = CGPoint(
                    x: center.x + radius * cos(angle),
                    y: center.y + radius * sin(angle)
                )
                if i == 0 {
                    path.move(to: point)
                } else {
                    path.addLine(to: point)
                }
            }
            path.close()
            path.fill()
        }.withRenderingMode(.alwaysOriginal)
    }

    // MARK: - Camera (retro Instagram camera silhouette)

    static func cameraIcon(color: UIColor) -> UIImage {
        let size = cameraIconSize
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            color.setFill()
            color.setStroke()

            // Camera body - rounded rectangle
            let bodyRect = CGRect(x: size.width * 0.05, y: size.height * 0.22,
                                  width: size.width * 0.90, height: size.height * 0.68)
            let bodyPath = UIBezierPath(roundedRect: bodyRect, cornerRadius: 3.0)
            bodyPath.fill()

            // Viewfinder bump on top
            let bumpPath = UIBezierPath(roundedRect: CGRect(
                x: size.width * 0.30, y: size.height * 0.08,
                width: size.width * 0.25, height: size.height * 0.18
            ), cornerRadius: 2.0)
            bumpPath.fill()

            // Flash circle top-right
            let flashCenter = CGPoint(x: size.width * 0.78, y: size.height * 0.22)
            let flashPath = UIBezierPath(arcCenter: flashCenter, radius: size.width * 0.06,
                                         startAngle: 0, endAngle: .pi * 2, clockwise: true)
            flashPath.fill()

            // Lens circle - cut out then draw ring
            let lensCenter = CGPoint(x: size.width * 0.48, y: size.height * 0.58)
            let lensOuterRadius: CGFloat = size.width * 0.20
            let lensInnerRadius: CGFloat = size.width * 0.13

            // Draw lens as a ring (lighter shade)
            let ringPath = UIBezierPath(arcCenter: lensCenter, radius: lensOuterRadius,
                                        startAngle: 0, endAngle: .pi * 2, clockwise: true)
            UIColor.black.withAlphaComponent(0.25).setFill()
            ringPath.fill()

            let innerLens = UIBezierPath(arcCenter: lensCenter, radius: lensInnerRadius,
                                         startAngle: 0, endAngle: .pi * 2, clockwise: true)
            color.setFill()
            innerLens.fill()

            // Small highlight dot in lens
            let highlightCenter = CGPoint(x: lensCenter.x - lensInnerRadius * 0.3,
                                          y: lensCenter.y - lensInnerRadius * 0.3)
            let highlightPath = UIBezierPath(arcCenter: highlightCenter, radius: lensInnerRadius * 0.25,
                                             startAngle: 0, endAngle: .pi * 2, clockwise: true)
            UIColor.white.withAlphaComponent(0.5).setFill()
            highlightPath.fill()
        }.withRenderingMode(.alwaysOriginal)
    }

    // MARK: - Activity (speech bubble with heart inside)

    static func heartBubbleIcon(color: UIColor) -> UIImage {
        let size = iconSize
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            color.setFill()

            // Speech bubble shape
            let bubblePath = UIBezierPath()
            let bw = size.width * 0.92
            let bh = size.height * 0.70
            let bx = (size.width - bw) / 2
            let by = size.height * 0.04
            let cr: CGFloat = size.width * 0.18

            // Rounded rectangle bubble
            bubblePath.move(to: CGPoint(x: bx + cr, y: by))
            bubblePath.addLine(to: CGPoint(x: bx + bw - cr, y: by))
            bubblePath.addArc(withCenter: CGPoint(x: bx + bw - cr, y: by + cr),
                              radius: cr, startAngle: -.pi / 2, endAngle: 0, clockwise: true)
            bubblePath.addLine(to: CGPoint(x: bx + bw, y: by + bh - cr))
            bubblePath.addArc(withCenter: CGPoint(x: bx + bw - cr, y: by + bh - cr),
                              radius: cr, startAngle: 0, endAngle: .pi / 2, clockwise: true)
            // Tail
            bubblePath.addLine(to: CGPoint(x: size.width * 0.42, y: by + bh))
            bubblePath.addLine(to: CGPoint(x: size.width * 0.22, y: size.height * 0.94))
            bubblePath.addLine(to: CGPoint(x: size.width * 0.28, y: by + bh))
            bubblePath.addLine(to: CGPoint(x: bx + cr, y: by + bh))
            bubblePath.addArc(withCenter: CGPoint(x: bx + cr, y: by + bh - cr),
                              radius: cr, startAngle: .pi / 2, endAngle: .pi, clockwise: true)
            bubblePath.addLine(to: CGPoint(x: bx, y: by + cr))
            bubblePath.addArc(withCenter: CGPoint(x: bx + cr, y: by + cr),
                              radius: cr, startAngle: .pi, endAngle: -.pi / 2, clockwise: true)
            bubblePath.close()
            bubblePath.fill()

            // Heart inside the bubble
            let heartCenterX = size.width * 0.50
            let heartCenterY = size.height * 0.36
            let heartScale: CGFloat = size.width * 0.14

            let heartPath = UIBezierPath()
            heartPath.move(to: CGPoint(x: heartCenterX, y: heartCenterY + heartScale * 0.9))
            // Left curve
            heartPath.addCurve(
                to: CGPoint(x: heartCenterX - heartScale, y: heartCenterY - heartScale * 0.2),
                controlPoint1: CGPoint(x: heartCenterX - heartScale * 0.1, y: heartCenterY + heartScale * 0.5),
                controlPoint2: CGPoint(x: heartCenterX - heartScale, y: heartCenterY + heartScale * 0.2)
            )
            // Left top arc
            heartPath.addArc(withCenter: CGPoint(x: heartCenterX - heartScale * 0.5, y: heartCenterY - heartScale * 0.2),
                             radius: heartScale * 0.52,
                             startAngle: .pi, endAngle: 0, clockwise: true)
            // Right top arc
            heartPath.addArc(withCenter: CGPoint(x: heartCenterX + heartScale * 0.5, y: heartCenterY - heartScale * 0.2),
                             radius: heartScale * 0.52,
                             startAngle: .pi, endAngle: 0, clockwise: true)
            // Right curve
            heartPath.addCurve(
                to: CGPoint(x: heartCenterX, y: heartCenterY + heartScale * 0.9),
                controlPoint1: CGPoint(x: heartCenterX + heartScale, y: heartCenterY + heartScale * 0.2),
                controlPoint2: CGPoint(x: heartCenterX + heartScale * 0.1, y: heartCenterY + heartScale * 0.5)
            )
            heartPath.close()

            // Cut heart out (make it the background color to create a cutout effect)
            // We use clear blend mode to punch through
            let c = ctx.cgContext
            c.setBlendMode(.clear)
            heartPath.fill()
            c.setBlendMode(.normal)
        }.withRenderingMode(.alwaysOriginal)
    }

    // MARK: - Profile (contact card / rectangle with lines)

    static func cardIcon(color: UIColor) -> UIImage {
        let size = iconSize
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            color.setFill()
            color.setStroke()

            // Card rectangle
            let cardRect = CGRect(x: size.width * 0.06, y: size.height * 0.12,
                                  width: size.width * 0.88, height: size.height * 0.76)
            let cardPath = UIBezierPath(roundedRect: cardRect, cornerRadius: 2.0)
            cardPath.fill()

            // Person silhouette circle (head)
            let headCenter = CGPoint(x: size.width * 0.30, y: size.height * 0.38)
            let headPath = UIBezierPath(arcCenter: headCenter, radius: size.width * 0.08,
                                        startAngle: 0, endAngle: .pi * 2, clockwise: true)

            // Person body arc
            let bodyPath = UIBezierPath()
            bodyPath.addArc(withCenter: CGPoint(x: size.width * 0.30, y: size.height * 0.72),
                           radius: size.width * 0.12,
                           startAngle: .pi, endAngle: 0, clockwise: true)

            // Lines on right side
            let line1 = UIBezierPath(roundedRect: CGRect(
                x: size.width * 0.52, y: size.height * 0.35,
                width: size.width * 0.32, height: size.height * 0.06
            ), cornerRadius: 1)

            let line2 = UIBezierPath(roundedRect: CGRect(
                x: size.width * 0.52, y: size.height * 0.50,
                width: size.width * 0.24, height: size.height * 0.06
            ), cornerRadius: 1)

            let line3 = UIBezierPath(roundedRect: CGRect(
                x: size.width * 0.52, y: size.height * 0.65,
                width: size.width * 0.18, height: size.height * 0.06
            ), cornerRadius: 1)

            // Cut out details with clear
            let c = ctx.cgContext
            c.setBlendMode(.clear)
            headPath.fill()
            bodyPath.fill()
            line1.fill()
            line2.fill()
            line3.fill()
            c.setBlendMode(.normal)
        }.withRenderingMode(.alwaysOriginal)
    }
}

// MARK: - CustomTabBar

class CustomTabBar: UITabBar {

    private var customButtons: [UIButton] = []
    private let buttonContainer = UIView()
    private var _selectedIndex: Int = 0

    var onTabSelected: ((Int) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        // Remove default tab bar rendering
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = nil
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        standardAppearance = appearance
        scrollEdgeAppearance = appearance

        isTranslucent = false
        barTintColor = SkeuomorphicTheme.tabBarBottom

        // Hide default tab bar items by making them transparent
        tintColor = .clear
        unselectedItemTintColor = .clear

        // Button container
        buttonContainer.translatesAutoresizingMaskIntoConstraints = false
        buttonContainer.isUserInteractionEnabled = true
        addSubview(buttonContainer)

        createCustomButtons()
    }

    private func createCustomButtons() {
        // Remove old buttons
        customButtons.forEach { $0.removeFromSuperview() }
        customButtons.removeAll()

        let icons: [(UIColor) -> UIImage] = [
            TabBarIconRenderer.homeIcon,
            TabBarIconRenderer.starburstIcon,
            TabBarIconRenderer.cameraIcon,
            TabBarIconRenderer.heartBubbleIcon,
            TabBarIconRenderer.cardIcon
        ]

        for i in 0..<5 {
            let btn = UIButton(type: .custom)
            btn.tag = i
            btn.addTarget(self, action: #selector(customTabTapped(_:)), for: .touchUpInside)
            btn.translatesAutoresizingMaskIntoConstraints = false
            buttonContainer.addSubview(btn)
            customButtons.append(btn)

            let color = (i == _selectedIndex) ? SkeuomorphicTheme.tabBarIconSelected : SkeuomorphicTheme.tabBarIconNormal
            let icon = icons[i](color)
            btn.setImage(icon, for: .normal)
        }
    }

    @objc private func customTabTapped(_ sender: UIButton) {
        let index = sender.tag
        guard index != _selectedIndex else { return }

        _selectedIndex = index
        updateButtonIcons()
        onTabSelected?(index)

        // Also update the actual UITabBarController selected index
        if let tabBarController = (self.next as? UIViewController)?.tabBarController ??
            findTabBarController() {
            tabBarController.selectedIndex = index
        }
    }

    private func findTabBarController() -> UITabBarController? {
        var responder: UIResponder? = self
        while let next = responder?.next {
            if let tbc = next as? UITabBarController {
                return tbc
            }
            responder = next
        }
        return nil
    }

    func setSelectedIndex(_ index: Int) {
        _selectedIndex = index
        updateButtonIcons()
    }

    private func updateButtonIcons() {
        let icons: [(UIColor) -> UIImage] = [
            TabBarIconRenderer.homeIcon,
            TabBarIconRenderer.starburstIcon,
            TabBarIconRenderer.cameraIcon,
            TabBarIconRenderer.heartBubbleIcon,
            TabBarIconRenderer.cardIcon
        ]

        for (i, btn) in customButtons.enumerated() {
            let color = (i == _selectedIndex) ? SkeuomorphicTheme.tabBarIconSelected : SkeuomorphicTheme.tabBarIconNormal
            btn.setImage(icons[i](color), for: .normal)
        }
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        // Draw dark charcoal-steel gradient background
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let colors = [
            SkeuomorphicTheme.tabBarTop.cgColor,
            SkeuomorphicTheme.tabBarBottom.cgColor
        ] as CFArray

        guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0]) else { return }

        context.drawLinearGradient(
            gradient,
            start: CGPoint(x: rect.midX, y: rect.minY),
            end: CGPoint(x: rect.midX, y: rect.maxY),
            options: []
        )

        // 1px subtle highlight line at very top
        context.setStrokeColor(UIColor(white: 1.0, alpha: 0.08).cgColor)
        context.setLineWidth(1.0)
        context.move(to: CGPoint(x: 0, y: 0.5))
        context.addLine(to: CGPoint(x: rect.width, y: 0.5))
        context.strokePath()

        // Inner shadow at top for depth - draw a dark strip just below top
        let shadowGradientColors = [
            UIColor.black.withAlphaComponent(0.35).cgColor,
            UIColor.black.withAlphaComponent(0.0).cgColor
        ] as CFArray
        if let shadowGrad = CGGradient(colorsSpace: colorSpace, colors: shadowGradientColors, locations: [0.0, 1.0]) {
            context.drawLinearGradient(
                shadowGrad,
                start: CGPoint(x: rect.midX, y: 1.0),
                end: CGPoint(x: rect.midX, y: 5.0),
                options: []
            )
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        // Position the button container at the top of the tab bar (above safe area)
        let tabHeight: CGFloat = 50
        buttonContainer.frame = CGRect(x: 0, y: 0, width: bounds.width, height: tabHeight)

        // Layout custom buttons equally spaced
        let count = customButtons.count
        guard count > 0 else { return }
        let buttonWidth = bounds.width / CGFloat(count)

        for (i, btn) in customButtons.enumerated() {
            btn.frame = CGRect(x: CGFloat(i) * buttonWidth, y: 0,
                               width: buttonWidth, height: tabHeight)
        }

        // Hide the default UITabBarButton views
        for subview in subviews {
            let className = String(describing: type(of: subview))
            if className == "UITabBarButton" {
                subview.alpha = 0
                subview.isUserInteractionEnabled = false
            }
        }
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        var sizeThatFits = super.sizeThatFits(size)
        let safeAreaBottom = safeAreaInsets.bottom
        sizeThatFits.height = 50 + safeAreaBottom
        return sizeThatFits
    }

    // Extend hit testing to include our custom buttons
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if !isHidden && alpha > 0 {
            let convertedPoint = buttonContainer.convert(point, from: self)
            if let hitView = buttonContainer.hitTest(convertedPoint, with: event) {
                return hitView
            }
        }
        return super.hitTest(point, with: event)
    }
}
