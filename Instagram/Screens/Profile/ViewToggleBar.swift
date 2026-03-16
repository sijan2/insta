import UIKit

protocol ViewToggleBarDelegate: AnyObject {
    func viewToggleBar(_ bar: ViewToggleBar, didSelectMode mode: ViewToggleBar.DisplayMode)
}

class ViewToggleBar: UIView {

    enum DisplayMode: Int {
        case grid = 0
        case list = 1
        case map = 2
    }

    weak var delegate: ViewToggleBarDelegate?

    private let gridButton = UIButton(type: .custom)
    private let listButton = UIButton(type: .custom)
    private let mapButton = UIButton(type: .custom)
    private let separator1 = UIView()
    private let separator2 = UIView()
    private let topBorder = UIView()
    private let bottomBorder = UIView()

    private var selectedMode: DisplayMode = .grid {
        didSet { updateSelection() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = SkeuomorphicTheme.contentWhite

        // Top border
        topBorder.translatesAutoresizingMaskIntoConstraints = false
        topBorder.backgroundColor = SkeuomorphicTheme.lightGrayBorder
        addSubview(topBorder)

        // Bottom border
        bottomBorder.translatesAutoresizingMaskIntoConstraints = false
        bottomBorder.backgroundColor = SkeuomorphicTheme.lightGrayBorder
        addSubview(bottomBorder)

        // Grid button - 3x3 dots drawn programmatically
        gridButton.translatesAutoresizingMaskIntoConstraints = false
        gridButton.setImage(createGridIcon(color: SkeuomorphicTheme.navBarTop), for: .normal)
        gridButton.tag = DisplayMode.grid.rawValue
        gridButton.addTarget(self, action: #selector(modeTapped(_:)), for: .touchUpInside)
        addSubview(gridButton)

        // List button - horizontal lines drawn programmatically
        listButton.translatesAutoresizingMaskIntoConstraints = false
        listButton.setImage(createListIcon(color: SkeuomorphicTheme.grayText), for: .normal)
        listButton.tag = DisplayMode.list.rawValue
        listButton.addTarget(self, action: #selector(modeTapped(_:)), for: .touchUpInside)
        addSubview(listButton)

        // Map button with pin + "Photo Map" + chevron ">"
        mapButton.translatesAutoresizingMaskIntoConstraints = false
        mapButton.tag = DisplayMode.map.rawValue
        mapButton.addTarget(self, action: #selector(modeTapped(_:)), for: .touchUpInside)
        updateMapButtonTitle(selected: false)
        addSubview(mapButton)

        // Vertical separators (full height of bar)
        separator1.translatesAutoresizingMaskIntoConstraints = false
        separator1.backgroundColor = SkeuomorphicTheme.lightGrayBorder
        addSubview(separator1)

        separator2.translatesAutoresizingMaskIntoConstraints = false
        separator2.backgroundColor = SkeuomorphicTheme.lightGrayBorder
        addSubview(separator2)

        setupConstraints()
        updateSelection()
    }

    private func createGridIcon(color: UIColor) -> UIImage {
        let size = CGSize(width: 22, height: 22)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            color.setFill()
            let dotSize: CGFloat = 4.0
            let spacing: CGFloat = 3.0
            let totalWidth = 3 * dotSize + 2 * spacing
            let startX = (size.width - totalWidth) / 2
            let startY = (size.height - totalWidth) / 2

            for row in 0..<3 {
                for col in 0..<3 {
                    let x = startX + CGFloat(col) * (dotSize + spacing)
                    let y = startY + CGFloat(row) * (dotSize + spacing)
                    let dotRect = CGRect(x: x, y: y, width: dotSize, height: dotSize)
                    UIBezierPath(roundedRect: dotRect, cornerRadius: 0.5).fill()
                }
            }
        }.withRenderingMode(.alwaysOriginal)
    }

    private func createListIcon(color: UIColor) -> UIImage {
        let size = CGSize(width: 22, height: 22)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            color.setFill()
            let lineHeight: CGFloat = 2.0
            let spacing: CGFloat = 4.0
            let lineWidth: CGFloat = 16.0
            let totalHeight = 3 * lineHeight + 2 * spacing
            let startX = (size.width - lineWidth) / 2
            let startY = (size.height - totalHeight) / 2

            for i in 0..<3 {
                let y = startY + CGFloat(i) * (lineHeight + spacing)
                let lineRect = CGRect(x: startX, y: y, width: lineWidth, height: lineHeight)
                UIBezierPath(roundedRect: lineRect, cornerRadius: 1.0).fill()
            }
        }.withRenderingMode(.alwaysOriginal)
    }

    private func updateMapButtonTitle(selected: Bool) {
        let color = selected ? SkeuomorphicTheme.navBarTop : SkeuomorphicTheme.grayText

        let pinAttachment = NSTextAttachment()
        let pinConfig = UIImage.SymbolConfiguration(pointSize: 12, weight: .medium)
        pinAttachment.image = UIImage(systemName: "mappin", withConfiguration: pinConfig)?
            .withTintColor(color, renderingMode: .alwaysOriginal)

        let str = NSMutableAttributedString(attachment: pinAttachment)
        str.append(NSAttributedString(
            string: " Photo Map ",
            attributes: [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: color
            ]
        ))

        let chevronAttachment = NSTextAttachment()
        let chevronConfig = UIImage.SymbolConfiguration(pointSize: 9, weight: .semibold)
        chevronAttachment.image = UIImage(systemName: "chevron.right", withConfiguration: chevronConfig)?
            .withTintColor(color, renderingMode: .alwaysOriginal)
        str.append(NSAttributedString(attachment: chevronAttachment))

        mapButton.setAttributedTitle(str, for: .normal)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            topBorder.topAnchor.constraint(equalTo: topAnchor),
            topBorder.leadingAnchor.constraint(equalTo: leadingAnchor),
            topBorder.trailingAnchor.constraint(equalTo: trailingAnchor),
            topBorder.heightAnchor.constraint(equalToConstant: 1),

            bottomBorder.bottomAnchor.constraint(equalTo: bottomAnchor),
            bottomBorder.leadingAnchor.constraint(equalTo: leadingAnchor),
            bottomBorder.trailingAnchor.constraint(equalTo: trailingAnchor),
            bottomBorder.heightAnchor.constraint(equalToConstant: 1),

            // Grid button - first third
            gridButton.topAnchor.constraint(equalTo: topAnchor),
            gridButton.leadingAnchor.constraint(equalTo: leadingAnchor),
            gridButton.bottomAnchor.constraint(equalTo: bottomAnchor),
            gridButton.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 1.0 / 3.0),

            // Separator 1 - full height
            separator1.topAnchor.constraint(equalTo: topAnchor),
            separator1.bottomAnchor.constraint(equalTo: bottomAnchor),
            separator1.leadingAnchor.constraint(equalTo: gridButton.trailingAnchor),
            separator1.widthAnchor.constraint(equalToConstant: 1),

            // List button - second third
            listButton.topAnchor.constraint(equalTo: topAnchor),
            listButton.leadingAnchor.constraint(equalTo: separator1.trailingAnchor),
            listButton.bottomAnchor.constraint(equalTo: bottomAnchor),
            listButton.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 1.0 / 3.0),

            // Separator 2 - full height
            separator2.topAnchor.constraint(equalTo: topAnchor),
            separator2.bottomAnchor.constraint(equalTo: bottomAnchor),
            separator2.leadingAnchor.constraint(equalTo: listButton.trailingAnchor),
            separator2.widthAnchor.constraint(equalToConstant: 1),

            // Map button - last third
            mapButton.topAnchor.constraint(equalTo: topAnchor),
            mapButton.leadingAnchor.constraint(equalTo: separator2.trailingAnchor),
            mapButton.bottomAnchor.constraint(equalTo: bottomAnchor),
            mapButton.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])
    }

    @objc private func modeTapped(_ sender: UIButton) {
        guard let mode = DisplayMode(rawValue: sender.tag) else { return }
        selectedMode = mode
        delegate?.viewToggleBar(self, didSelectMode: mode)
    }

    private func updateSelection() {
        // Grid
        if selectedMode == .grid {
            gridButton.setImage(createGridIcon(color: SkeuomorphicTheme.navBarTop), for: .normal)
            gridButton.backgroundColor = UIColor(white: 0.93, alpha: 1.0)
        } else {
            gridButton.setImage(createGridIcon(color: SkeuomorphicTheme.grayText), for: .normal)
            gridButton.backgroundColor = .clear
        }

        // List
        if selectedMode == .list {
            listButton.setImage(createListIcon(color: SkeuomorphicTheme.navBarTop), for: .normal)
            listButton.backgroundColor = UIColor(white: 0.93, alpha: 1.0)
        } else {
            listButton.setImage(createListIcon(color: SkeuomorphicTheme.grayText), for: .normal)
            listButton.backgroundColor = .clear
        }

        // Map
        let mapSelected = selectedMode == .map
        updateMapButtonTitle(selected: mapSelected)
        mapButton.backgroundColor = mapSelected ? UIColor(white: 0.93, alpha: 1.0) : .clear
    }

    override var intrinsicContentSize: CGSize {
        return CGSize(width: UIView.noIntrinsicMetric, height: 44)
    }
}
