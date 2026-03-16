import UIKit
import Photos
import CoreImage

protocol PhotoEditViewControllerDelegate: AnyObject {
    func photoEditViewControllerDidCancel(_ controller: PhotoEditViewController)
    func photoEditViewController(_ controller: PhotoEditViewController, didFinishWith image: UIImage, filter: InstagramFilterType)
}

final class PhotoEditViewController: UIViewController {

    private enum EditTool: Equatable {
        case filter
        case blur
    }

    private enum TiltShiftMode: Equatable {
        case off
        case linear
        case radial
    }

    weak var delegate: PhotoEditViewControllerDelegate?

    private let originalImage: UIImage
    private let initialFilter: InstagramFilterType
    private var currentFilter: InstagramFilterType = .normal
    private var editedImage: UIImage?
    private var renderWorkItem: DispatchWorkItem?
    private let renderStateLock = NSLock()
    private var currentRenderID = UUID()
    private var rotationQuarterTurns = 0
    private var isBorderEnabled = false
    private var selectedTool: EditTool = .filter
    private var tiltShiftMode: TiltShiftMode = .off
    private let tiltShiftContext = CIContext(options: [.useSoftwareRenderer: false])

    private let previewImageView = UIImageView()
    private let toolbarBackgroundView = UIImageView()
    private let accessoryContainer = UIView()
    private let filterPicker = FilterPickerView()
    private let tiltShiftControlsView = UIView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)

    private let rotateButton = UIButton(type: .custom)
    private let borderButton = UIButton(type: .custom)
    private let filterButton = UIButton(type: .custom)
    private let blurButton = UIButton(type: .custom)
    private let tiltShiftBackgroundView = UIImageView()
    private let linearTiltShiftButton = UIButton(type: .custom)
    private let radialTiltShiftButton = UIButton(type: .custom)
    private let tiltShiftHintLabel = UILabel()

    private weak var nextNavButton: UIButton?

    init(image: UIImage, initialFilter: InstagramFilterType = .normal) {
        self.originalImage = image
        self.initialFilter = initialFilter
        self.currentFilter = initialFilter
        self.editedImage = image
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        InstagramFilter.shared.preloadAllFilters()
        setupNavigationBar()
        setupUI()
        filterPicker.setSourceImage(originalImage)
        filterPicker.selectFilter(initialFilter)
        renderCurrentImage()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        tabBarController?.tabBar.isHidden = true
        applyLegacyNavigationBarAppearance()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        renderWorkItem?.cancel()
    }

    private func setupNavigationBar() {
        let titleLabel = EmbossedLabel()
        titleLabel.text = "EDIT"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textColor = .white
        titleLabel.embossStyle = .raised
        titleLabel.sizeToFit()
        navigationItem.titleView = titleLabel

        let libraryButton = makeLegacyNavigationButton(
            title: "Library",
            normalBackground: "navbar-button-dark",
            highlightedBackground: "navbar-button-dark-active",
            disabledBackground: "navbar-button-dark"
        )
        libraryButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: libraryButton)

        let nextButton = makeLegacyNavigationButton(
            title: "Next",
            normalBackground: "navbar-button-green",
            highlightedBackground: "navbar-button-green-active",
            disabledBackground: "navbar-button-green-disabled"
        )
        nextButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        nextNavButton = nextButton
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: nextButton)
    }

    private func setupUI() {
        view.backgroundColor = .black

        previewImageView.translatesAutoresizingMaskIntoConstraints = false
        previewImageView.contentMode = .scaleAspectFill
        previewImageView.clipsToBounds = true
        previewImageView.backgroundColor = .black
        view.addSubview(previewImageView)

        toolbarBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        toolbarBackgroundView.contentMode = .scaleToFill
        toolbarBackgroundView.image = UIImage(named: "toolbar-bg")?.resizableImage(
            withCapInsets: UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20),
            resizingMode: .stretch
        )
        toolbarBackgroundView.isUserInteractionEnabled = true
        view.addSubview(toolbarBackgroundView)

        accessoryContainer.translatesAutoresizingMaskIntoConstraints = false
        accessoryContainer.backgroundColor = .clear
        view.addSubview(accessoryContainer)

        filterPicker.translatesAutoresizingMaskIntoConstraints = false
        filterPicker.delegate = self
        accessoryContainer.addSubview(filterPicker)

        setupToolbarButtons()
        setupTiltShiftControls()

        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.color = .white
        activityIndicator.hidesWhenStopped = true
        view.addSubview(activityIndicator)

        NSLayoutConstraint.activate([
            previewImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            previewImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            previewImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            previewImageView.heightAnchor.constraint(equalTo: previewImageView.widthAnchor),

            toolbarBackgroundView.topAnchor.constraint(equalTo: previewImageView.bottomAnchor),
            toolbarBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbarBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbarBackgroundView.heightAnchor.constraint(equalToConstant: 44),

            accessoryContainer.topAnchor.constraint(equalTo: toolbarBackgroundView.bottomAnchor),
            accessoryContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            accessoryContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            accessoryContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            filterPicker.topAnchor.constraint(equalTo: accessoryContainer.topAnchor),
            filterPicker.leadingAnchor.constraint(equalTo: accessoryContainer.leadingAnchor),
            filterPicker.trailingAnchor.constraint(equalTo: accessoryContainer.trailingAnchor),
            filterPicker.bottomAnchor.constraint(equalTo: accessoryContainer.bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: previewImageView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: previewImageView.centerYAnchor),
        ])

        refreshToolbarAppearance()
        refreshAccessoryState()
    }

    private func setupToolbarButtons() {
        let stackView = UIStackView(arrangedSubviews: [rotateButton, borderButton, filterButton, blurButton])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
        toolbarBackgroundView.addSubview(stackView)

        [rotateButton, borderButton, filterButton, blurButton].forEach { button in
            button.imageView?.contentMode = .scaleAspectFit
        }

        rotateButton.addTarget(self, action: #selector(rotateTapped), for: .touchUpInside)
        borderButton.addTarget(self, action: #selector(borderTapped), for: .touchUpInside)
        filterButton.addTarget(self, action: #selector(filterToolTapped), for: .touchUpInside)
        blurButton.addTarget(self, action: #selector(blurToolTapped), for: .touchUpInside)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: toolbarBackgroundView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: toolbarBackgroundView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: toolbarBackgroundView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: toolbarBackgroundView.bottomAnchor),
        ])
    }

    private func setupTiltShiftControls() {
        tiltShiftControlsView.translatesAutoresizingMaskIntoConstraints = false
        tiltShiftControlsView.isHidden = true
        accessoryContainer.addSubview(tiltShiftControlsView)

        let backgroundView = UIImageView()
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        backgroundView.contentMode = .scaleToFill
        backgroundView.image = UIImage(named: "filterChooserBackground")?.resizableImage(
            withCapInsets: UIEdgeInsets(top: 24, left: 24, bottom: 24, right: 24),
            resizingMode: .stretch
        )
        tiltShiftControlsView.addSubview(backgroundView)

        tiltShiftBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        tiltShiftBackgroundView.image = UIImage(named: "tiltShiftButton")
        tiltShiftBackgroundView.contentMode = .scaleAspectFit
        tiltShiftControlsView.addSubview(tiltShiftBackgroundView)

        linearTiltShiftButton.translatesAutoresizingMaskIntoConstraints = false
        linearTiltShiftButton.imageView?.contentMode = .scaleAspectFit
        linearTiltShiftButton.addTarget(self, action: #selector(linearTiltShiftTapped), for: .touchUpInside)
        tiltShiftControlsView.addSubview(linearTiltShiftButton)

        radialTiltShiftButton.translatesAutoresizingMaskIntoConstraints = false
        radialTiltShiftButton.imageView?.contentMode = .scaleAspectFit
        radialTiltShiftButton.addTarget(self, action: #selector(radialTiltShiftTapped), for: .touchUpInside)
        tiltShiftControlsView.addSubview(radialTiltShiftButton)

        tiltShiftHintLabel.translatesAutoresizingMaskIntoConstraints = false
        tiltShiftHintLabel.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        tiltShiftHintLabel.textColor = UIColor(white: 0.85, alpha: 1.0)
        tiltShiftHintLabel.textAlignment = .center
        tiltShiftHintLabel.text = "Tilt Shift"
        tiltShiftControlsView.addSubview(tiltShiftHintLabel)

        NSLayoutConstraint.activate([
            tiltShiftControlsView.topAnchor.constraint(equalTo: accessoryContainer.topAnchor),
            tiltShiftControlsView.leadingAnchor.constraint(equalTo: accessoryContainer.leadingAnchor),
            tiltShiftControlsView.trailingAnchor.constraint(equalTo: accessoryContainer.trailingAnchor),
            tiltShiftControlsView.bottomAnchor.constraint(equalTo: accessoryContainer.bottomAnchor),

            backgroundView.topAnchor.constraint(equalTo: tiltShiftControlsView.topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: tiltShiftControlsView.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: tiltShiftControlsView.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: tiltShiftControlsView.bottomAnchor),

            tiltShiftBackgroundView.centerXAnchor.constraint(equalTo: tiltShiftControlsView.centerXAnchor),
            tiltShiftBackgroundView.topAnchor.constraint(equalTo: tiltShiftControlsView.topAnchor, constant: 16),
            tiltShiftBackgroundView.widthAnchor.constraint(equalToConstant: 101),
            tiltShiftBackgroundView.heightAnchor.constraint(equalToConstant: 30),

            linearTiltShiftButton.leadingAnchor.constraint(equalTo: tiltShiftBackgroundView.leadingAnchor),
            linearTiltShiftButton.topAnchor.constraint(equalTo: tiltShiftBackgroundView.topAnchor),
            linearTiltShiftButton.bottomAnchor.constraint(equalTo: tiltShiftBackgroundView.bottomAnchor),
            linearTiltShiftButton.widthAnchor.constraint(equalToConstant: 50),

            radialTiltShiftButton.trailingAnchor.constraint(equalTo: tiltShiftBackgroundView.trailingAnchor),
            radialTiltShiftButton.topAnchor.constraint(equalTo: tiltShiftBackgroundView.topAnchor),
            radialTiltShiftButton.bottomAnchor.constraint(equalTo: tiltShiftBackgroundView.bottomAnchor),
            radialTiltShiftButton.widthAnchor.constraint(equalToConstant: 50),

            tiltShiftHintLabel.topAnchor.constraint(equalTo: tiltShiftBackgroundView.bottomAnchor, constant: 12),
            tiltShiftHintLabel.leadingAnchor.constraint(equalTo: tiltShiftControlsView.leadingAnchor, constant: 16),
            tiltShiftHintLabel.trailingAnchor.constraint(equalTo: tiltShiftControlsView.trailingAnchor, constant: -16),
        ])
    }

    private func applyLegacyNavigationBarAppearance() {
        guard let navigationBar = navigationController?.navigationBar else { return }

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundImage = UIImage(named: "navigationBarBackgroundRetro")?.resizableImage(
            withCapInsets: UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20),
            resizingMode: .stretch
        )
        appearance.backgroundColor = UIColor(red: 0.24, green: 0.35, blue: 0.46, alpha: 1.0)
        appearance.shadowColor = UIColor.black.withAlphaComponent(0.25)
        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.compactAppearance = appearance
        navigationBar.tintColor = .white
        navigationBar.isTranslucent = false
    }

    private func makeLegacyNavigationButton(
        title: String,
        normalBackground: String,
        highlightedBackground: String,
        disabledBackground: String
    ) -> UIButton {
        var config = UIButton.Configuration.plain()
        config.title = title
        config.baseForegroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 1, trailing: 12)
        var titleAttributes = AttributeContainer()
        titleAttributes.font = UIFont.boldSystemFont(ofSize: 13)
        config.attributedTitle = AttributedString(title, attributes: titleAttributes)
        config.background.image = resizableButtonBackground(named: normalBackground)
        config.background.imageContentMode = .scaleToFill

        let button = UIButton(configuration: config)
        let normalBg = resizableButtonBackground(named: normalBackground)
        let highlightedBg = resizableButtonBackground(named: highlightedBackground)
        let disabledBg = resizableButtonBackground(named: disabledBackground)
        button.configurationUpdateHandler = { btn in
            var updated = btn.configuration ?? config
            if !btn.isEnabled {
                updated.background.image = disabledBg
                updated.baseForegroundColor = UIColor(white: 0.85, alpha: 1.0)
            } else if btn.isHighlighted {
                updated.background.image = highlightedBg
            } else {
                updated.background.image = normalBg
                updated.baseForegroundColor = .white
            }
            btn.configuration = updated
        }
        button.titleLabel?.layer.shadowColor = UIColor.black.cgColor
        button.titleLabel?.layer.shadowOpacity = 0.45
        button.titleLabel?.layer.shadowOffset = CGSize(width: 0, height: -1)
        button.titleLabel?.layer.shadowRadius = 0
        button.sizeToFit()
        button.frame.size.height = 30
        if button.frame.width < 58 {
            button.frame.size.width = 58
        }
        return button
    }

    private func resizableButtonBackground(named name: String) -> UIImage? {
        UIImage(named: name)?.resizableImage(
            withCapInsets: UIEdgeInsets(top: 0, left: 3, bottom: 0, right: 3),
            resizingMode: .stretch
        )
    }

    private func refreshToolbarAppearance() {
        rotateButton.setImage(UIImage(named: "glCameraIconRotate"), for: .normal)
        borderButton.setImage(
            UIImage(named: isBorderEnabled ? "glCameraIconBorder" : "glCameraIconBorderOff"),
            for: .normal
        )
        filterButton.setImage(
            UIImage(named: selectedTool == .filter ? "glCameraHideFilters" : "glCameraShowFilters"),
            for: .normal
        )
        blurButton.setImage(UIImage(named: "glCameraIconBlur"), for: .normal)

        rotateButton.alpha = 0.85
        borderButton.alpha = isBorderEnabled ? 1.0 : 0.75
        filterButton.alpha = selectedTool == .filter ? 1.0 : 0.75
        blurButton.alpha = selectedTool == .blur ? 1.0 : 0.75

        linearTiltShiftButton.setImage(
            UIImage(named: tiltShiftMode == .linear ? "tiltShiftLinearActive" : "tiltShiftLinearInactive"),
            for: .normal
        )
        radialTiltShiftButton.setImage(
            UIImage(named: tiltShiftMode == .radial ? "tiltShiftRadialActive" : "tiltShiftRadialInactive"),
            for: .normal
        )
    }

    private func refreshAccessoryState() {
        filterPicker.isHidden = selectedTool != .filter
        tiltShiftControlsView.isHidden = selectedTool != .blur
    }

    private func setNextButtonEnabled(_ enabled: Bool) {
        nextNavButton?.isEnabled = enabled
    }

    private func setCurrentRenderID(_ renderID: UUID) {
        renderStateLock.lock()
        currentRenderID = renderID
        renderStateLock.unlock()
    }

    private func isCurrentRender(_ renderID: UUID) -> Bool {
        renderStateLock.lock()
        let isCurrent = currentRenderID == renderID
        renderStateLock.unlock()
        return isCurrent
    }

    private func renderCurrentImage() {
        renderWorkItem?.cancel()

        let renderID = UUID()
        setCurrentRenderID(renderID)
        let baseImage = transformedBaseImage()

        activityIndicator.startAnimating()
        setNextButtonEnabled(false)

        let currentFilter = self.currentFilter
        let borderEnabled = self.isBorderEnabled
        let tiltShiftMode = self.tiltShiftMode
        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            guard self.isCurrentRender(renderID) else { return }

            var output = baseImage

            if currentFilter != .normal {
                output = InstagramFilter.shared.applyToUIImage(filter: currentFilter, to: output)
            }
            guard self.isCurrentRender(renderID) else { return }

            if tiltShiftMode != .off {
                output = self.applyTiltShift(to: output, mode: tiltShiftMode)
            }
            guard self.isCurrentRender(renderID) else { return }

            if borderEnabled {
                output = self.applyBorder(to: output)
            }

            DispatchQueue.main.async { [weak self] in
                guard let self = self, self.isCurrentRender(renderID) else { return }
                self.editedImage = output
                self.previewImageView.image = output
                self.activityIndicator.stopAnimating()
                self.setNextButtonEnabled(true)
            }
        }

        renderWorkItem = workItem
        DispatchQueue.global(qos: .userInitiated).async(execute: workItem)
    }

    private func transformedBaseImage() -> UIImage {
        rotate(image: originalImage, quarterTurns: rotationQuarterTurns)
    }

    private func rotate(image: UIImage, quarterTurns: Int) -> UIImage {
        let turns = ((quarterTurns % 4) + 4) % 4
        guard turns != 0 else { return image }

        let radians = CGFloat(turns) * (.pi / 2)
        let outputSize = turns.isMultiple(of: 2) ? image.size : CGSize(width: image.size.height, height: image.size.width)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        format.opaque = true

        return UIGraphicsImageRenderer(size: outputSize, format: format).image { _ in
            guard let context = UIGraphicsGetCurrentContext() else { return }
            context.translateBy(x: outputSize.width / 2, y: outputSize.height / 2)
            context.rotate(by: radians)
            image.draw(
                in: CGRect(
                    x: -image.size.width / 2,
                    y: -image.size.height / 2,
                    width: image.size.width,
                    height: image.size.height
                )
            )
        }
    }

    private func applyBorder(to image: UIImage) -> UIImage {
        let borderWidth = max(10, floor(min(image.size.width, image.size.height) * 0.035))
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        format.opaque = true

        return UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            UIColor.white.setFill()
            UIBezierPath(rect: CGRect(origin: .zero, size: image.size)).fill()
            image.draw(
                in: CGRect(
                    x: borderWidth,
                    y: borderWidth,
                    width: image.size.width - (borderWidth * 2),
                    height: image.size.height - (borderWidth * 2)
                )
            )
        }
    }

    private func applyTiltShift(to image: UIImage, mode: TiltShiftMode) -> UIImage {
        guard let inputCIImage = CIImage(image: image) else { return image }

        let blurFilter = CIFilter(name: "CIGaussianBlur")
        blurFilter?.setValue(inputCIImage, forKey: kCIInputImageKey)
        blurFilter?.setValue(10.0, forKey: kCIInputRadiusKey)

        guard let blurred = blurFilter?.outputImage?.cropped(to: inputCIImage.extent),
              let maskImage = tiltShiftMask(for: image.size, mode: mode),
              let maskCIImage = CIImage(image: maskImage) else {
            return image
        }

        let blend = CIFilter(name: "CIBlendWithMask")
        blend?.setValue(inputCIImage, forKey: kCIInputImageKey)
        blend?.setValue(blurred, forKey: kCIInputBackgroundImageKey)
        blend?.setValue(maskCIImage, forKey: kCIInputMaskImageKey)

        guard let output = blend?.outputImage?.cropped(to: inputCIImage.extent),
              let cgImage = tiltShiftContext.createCGImage(output, from: output.extent) else {
            return image
        }

        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }

    private func tiltShiftMask(for size: CGSize, mode: TiltShiftMode) -> UIImage? {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1.0
        format.opaque = true

        return UIGraphicsImageRenderer(size: size, format: format).image { rendererContext in
            let context = rendererContext.cgContext
            let rect = CGRect(origin: .zero, size: size)
            UIColor.black.setFill()
            context.fill(rect)

            let colorSpace = CGColorSpaceCreateDeviceRGB()

            switch mode {
            case .linear:
                let colors = [
                    UIColor.black.cgColor,
                    UIColor.white.cgColor,
                    UIColor.white.cgColor,
                    UIColor.black.cgColor,
                ] as CFArray
                let locations: [CGFloat] = [0.0, 0.32, 0.68, 1.0]
                guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: locations) else {
                    return
                }
                context.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: rect.midX, y: rect.minY),
                    end: CGPoint(x: rect.midX, y: rect.maxY),
                    options: []
                )
            case .radial:
                let colors = [
                    UIColor.white.cgColor,
                    UIColor.black.cgColor,
                ] as CFArray
                let locations: [CGFloat] = [0.0, 1.0]
                guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: locations) else {
                    return
                }
                let center = CGPoint(x: rect.midX, y: rect.midY)
                let startRadius = min(rect.width, rect.height) * 0.18
                let endRadius = min(rect.width, rect.height) * 0.48
                context.drawRadialGradient(
                    gradient,
                    startCenter: center,
                    startRadius: startRadius,
                    endCenter: center,
                    endRadius: endRadius,
                    options: []
                )
            case .off:
                break
            }
        }
    }

    @objc private func cancelTapped() {
        renderWorkItem?.cancel()
        delegate?.photoEditViewControllerDidCancel(self)
    }

    @objc private func saveTapped() {
        guard let imageToSave = editedImage else { return }

        activityIndicator.startAnimating()
        setNextButtonEnabled(false)

        PHPhotoLibrary.requestAuthorization(for: .addOnly) { [weak self] status in
            guard let self = self else { return }
            DispatchQueue.main.async {
                switch status {
                case .authorized, .limited:
                    self.saveImageToPhotos(imageToSave)
                case .denied, .restricted:
                    self.activityIndicator.stopAnimating()
                    self.setNextButtonEnabled(true)
                    self.showPermissionDeniedAlert()
                case .notDetermined:
                    self.activityIndicator.stopAnimating()
                    self.setNextButtonEnabled(true)
                @unknown default:
                    self.activityIndicator.stopAnimating()
                    self.setNextButtonEnabled(true)
                }
            }
        }
    }

    @objc private func rotateTapped() {
        rotationQuarterTurns = (rotationQuarterTurns + 1) % 4
        let sourceImage = transformedBaseImage()
        filterPicker.setSourceImage(sourceImage)
        filterPicker.selectFilter(currentFilter)
        renderCurrentImage()
    }

    @objc private func borderTapped() {
        isBorderEnabled.toggle()
        refreshToolbarAppearance()
        renderCurrentImage()
    }

    @objc private func filterToolTapped() {
        selectedTool = .filter
        refreshToolbarAppearance()
        refreshAccessoryState()
    }

    @objc private func blurToolTapped() {
        if selectedTool == .blur, tiltShiftMode != .off {
            tiltShiftMode = .off
            selectedTool = .filter
        } else {
            selectedTool = .blur
        }
        refreshToolbarAppearance()
        refreshAccessoryState()
        renderCurrentImage()
    }

    @objc private func linearTiltShiftTapped() {
        selectedTool = .blur
        tiltShiftMode = tiltShiftMode == .linear ? .off : .linear
        refreshToolbarAppearance()
        refreshAccessoryState()
        renderCurrentImage()
    }

    @objc private func radialTiltShiftTapped() {
        selectedTool = .blur
        tiltShiftMode = tiltShiftMode == .radial ? .off : .radial
        refreshToolbarAppearance()
        refreshAccessoryState()
        renderCurrentImage()
    }

    private func saveImageToPhotos(_ image: UIImage) {
        PHPhotoLibrary.shared().performChanges({
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        }) { [weak self] success, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.activityIndicator.stopAnimating()
                self.setNextButtonEnabled(true)

                if success {
                    self.showSaveSuccessAlert()
                } else {
                    self.showSaveErrorAlert(error: error)
                }
            }
        }
    }

    private func showSaveSuccessAlert() {
        let alert = UIAlertController(
            title: "Saved",
            message: "Photo saved to your library.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            guard let self = self else { return }
            self.delegate?.photoEditViewController(
                self,
                didFinishWith: self.editedImage ?? self.originalImage,
                filter: self.currentFilter
            )
        })
        present(alert, animated: true)
    }

    private func showSaveErrorAlert(error: Error?) {
        let message = error?.localizedDescription ?? "An unknown error occurred."
        let alert = UIAlertController(title: "Save Failed", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func showPermissionDeniedAlert() {
        let alert = UIAlertController(
            title: "Photo Access Required",
            message: "Please allow photo library access in Settings to save photos.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

extension PhotoEditViewController: FilterPickerViewDelegate {
    func filterPickerView(_ picker: FilterPickerView, didSelectFilter filter: InstagramFilterType) {
        currentFilter = filter
        renderCurrentImage()
    }
}
