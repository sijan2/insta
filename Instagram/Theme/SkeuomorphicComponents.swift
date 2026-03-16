import UIKit

// MARK: - GradientView

class GradientView: UIView {

    var colors: [UIColor] = [] {
        didSet { updateGradient() }
    }

    var startPoint: CGPoint = CGPoint(x: 0.5, y: 0.0) {
        didSet { updateGradient() }
    }

    var endPoint: CGPoint = CGPoint(x: 0.5, y: 1.0) {
        didSet { updateGradient() }
    }

    override class var layerClass: AnyClass {
        return CAGradientLayer.self
    }

    private var gradientLayer: CAGradientLayer {
        return layer as! CAGradientLayer
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    convenience init(colors: [UIColor], startPoint: CGPoint = CGPoint(x: 0.5, y: 0.0), endPoint: CGPoint = CGPoint(x: 0.5, y: 1.0)) {
        self.init(frame: .zero)
        self.colors = colors
        self.startPoint = startPoint
        self.endPoint = endPoint
        updateGradient()
    }

    private func updateGradient() {
        gradientLayer.colors = colors.map { $0.cgColor }
        gradientLayer.startPoint = startPoint
        gradientLayer.endPoint = endPoint
    }
}

// MARK: - BeveledButton

class BeveledButton: UIButton {

    private let gradientLayer = CAGradientLayer()
    private let glossLayer = CAGradientLayer()

    var gradientColors: [UIColor] = [
        SkeuomorphicTheme.followButtonTop,
        SkeuomorphicTheme.followButtonBottom
    ] {
        didSet { updateAppearance() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupButton()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupButton()
    }

    private func setupButton() {
        layer.cornerRadius = SkeuomorphicTheme.smallCornerRadius
        layer.masksToBounds = false
        clipsToBounds = false

        gradientLayer.cornerRadius = SkeuomorphicTheme.smallCornerRadius
        gradientLayer.masksToBounds = true
        layer.insertSublayer(gradientLayer, at: 0)

        glossLayer.colors = [
            UIColor.white.withAlphaComponent(0.3).cgColor,
            UIColor.white.withAlphaComponent(0.0).cgColor
        ]
        glossLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        glossLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        glossLayer.cornerRadius = SkeuomorphicTheme.smallCornerRadius
        glossLayer.masksToBounds = true
        layer.insertSublayer(glossLayer, above: gradientLayer)

        layer.borderWidth = SkeuomorphicTheme.standardBorder
        layer.borderColor = UIColor(white: 0.0, alpha: 0.2).cgColor

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.3
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 2.0

        titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        setTitleColor(.white, for: .normal)

        titleLabel?.shadowColor = UIColor.black.withAlphaComponent(0.4)
        titleLabel?.shadowOffset = CGSize(width: 0, height: -1)

        updateAppearance()
    }

    private func updateAppearance() {
        gradientLayer.colors = gradientColors.map { $0.cgColor }
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        glossLayer.frame = CGRect(x: 0, y: 0, width: bounds.width, height: bounds.height * 0.5)
    }

    override var isHighlighted: Bool {
        didSet {
            if isHighlighted {
                gradientLayer.opacity = 0.8
                layer.shadowOpacity = 0.15
            } else {
                gradientLayer.opacity = 1.0
                layer.shadowOpacity = 0.3
            }
        }
    }
}

// MARK: - EmbossedLabel

class EmbossedLabel: UILabel {

    enum EmbossStyle {
        case raised
        case pressed
    }

    var embossStyle: EmbossStyle = .raised {
        didSet { updateEmboss() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        updateEmboss()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        updateEmboss()
    }

    private func updateEmboss() {
        switch embossStyle {
        case .raised:
            shadowColor = UIColor.black.withAlphaComponent(0.5)
            shadowOffset = CGSize(width: 0, height: -1)
        case .pressed:
            shadowColor = UIColor.white.withAlphaComponent(0.7)
            shadowOffset = CGSize(width: 0, height: 1)
        }
    }
}

// MARK: - TexturedView

class TexturedView: UIView {

    var textureOpacity: CGFloat = 0.03 {
        didSet { updateTexture() }
    }

    var baseColor: UIColor = SkeuomorphicTheme.backgroundGray {
        didSet { updateTexture() }
    }

    private let textureLayer = CALayer()
    private var textureImage: UIImage?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        layer.addSublayer(textureLayer)
        updateTexture()
    }

    private func updateTexture() {
        backgroundColor = baseColor

        DispatchQueue.global(qos: .userInteractive).async { [weak self] in
            guard let self = self else { return }
            let image = SkeuomorphicTheme.noiseImage(opacity: self.textureOpacity)
            DispatchQueue.main.async {
                self.textureImage = image
                self.textureLayer.contents = image.cgImage
                self.textureLayer.contentsGravity = .resizeAspectFill
                self.setNeedsLayout()
            }
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        textureLayer.frame = bounds
    }
}

// MARK: - InnerShadowView

class InnerShadowView: UIView {

    var shadowColor: UIColor = .black {
        didSet { setNeedsLayout() }
    }

    var shadowOpacity: Float = 0.2 {
        didSet { setNeedsLayout() }
    }

    var shadowRadius: CGFloat = 3.0 {
        didSet { setNeedsLayout() }
    }

    var shadowOffset: CGSize = CGSize(width: 0, height: 2) {
        didSet { setNeedsLayout() }
    }

    var innerCornerRadius: CGFloat = 0 {
        didSet { setNeedsLayout() }
    }

    private let innerShadowLayer = CALayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        clipsToBounds = true
        layer.addSublayer(innerShadowLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        innerShadowLayer.frame = bounds

        let outerRect = bounds.insetBy(dx: -30, dy: -30)
        let outerPath = UIBezierPath(rect: outerRect)

        let innerRect = bounds
        let innerPath: UIBezierPath
        if innerCornerRadius > 0 {
            innerPath = UIBezierPath(roundedRect: innerRect, cornerRadius: innerCornerRadius)
        } else {
            innerPath = UIBezierPath(rect: innerRect)
        }

        outerPath.append(innerPath.reversing())

        innerShadowLayer.shadowPath = outerPath.cgPath
        innerShadowLayer.masksToBounds = true
        innerShadowLayer.shadowColor = shadowColor.cgColor
        innerShadowLayer.shadowOffset = shadowOffset
        innerShadowLayer.shadowOpacity = shadowOpacity
        innerShadowLayer.shadowRadius = shadowRadius
        innerShadowLayer.backgroundColor = UIColor.clear.cgColor
    }
}

// MARK: - SeparatorLine

class SeparatorLine: UIView {

    enum Style {
        case solid
        case gradient
    }

    var separatorStyle: Style = .solid {
        didSet { updateStyle() }
    }

    private let gradientLayer = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = SkeuomorphicTheme.separatorColor
        layer.addSublayer(gradientLayer)
        updateStyle()
    }

    private func updateStyle() {
        switch separatorStyle {
        case .solid:
            gradientLayer.isHidden = true
            backgroundColor = SkeuomorphicTheme.separatorColor
        case .gradient:
            gradientLayer.isHidden = false
            backgroundColor = .clear
            gradientLayer.colors = [
                UIColor.clear.cgColor,
                SkeuomorphicTheme.separatorColor.cgColor,
                SkeuomorphicTheme.separatorColor.cgColor,
                UIColor.clear.cgColor
            ]
            gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
            gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        }
    }

    override var intrinsicContentSize: CGSize {
        return CGSize(width: UIView.noIntrinsicMetric, height: 0.5)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }
}
