import UIKit
import AVFoundation
import Photos
import CoreImage

private final class CameraGridOverlayView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
        backgroundColor = .clear
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        isOpaque = false
        backgroundColor = .clear
        isUserInteractionEnabled = false
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        let lineWidth = 1.0 / UIScreen.main.scale
        context.setStrokeColor(UIColor.white.withAlphaComponent(0.45).cgColor)
        context.setLineWidth(lineWidth)

        let thirdWidth = rect.width / 3
        let thirdHeight = rect.height / 3

        for index in 1...2 {
            let x = CGFloat(index) * thirdWidth
            context.move(to: CGPoint(x: x, y: rect.minY))
            context.addLine(to: CGPoint(x: x, y: rect.maxY))
        }

        for index in 1...2 {
            let y = CGFloat(index) * thirdHeight
            context.move(to: CGPoint(x: rect.minX, y: y))
            context.addLine(to: CGPoint(x: rect.maxX, y: y))
        }

        context.strokePath()
    }
}

final class CameraViewController: UIViewController {

    private var captureSession: AVCaptureSession?
    private var photoOutput: AVCapturePhotoOutput?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var currentCameraPosition: AVCaptureDevice.Position = .back
    private var flashMode: AVCaptureDevice.FlashMode = .off
    private var isGridVisible = false
    private let sessionQueue = DispatchQueue(label: "com.instagram.camera.session", qos: .userInitiated)
    private let imageManager = PHCachingImageManager()
    private let filterStateLock = NSLock()

    private let topToolbarView = UIImageView()
    private let previewContainerView = UIView()
    private let previewShadowView = UIImageView()
    private let reviewImageView = UIImageView()
    private let reviewTrayView = UIImageView()
    private let gridOverlayView = CameraGridOverlayView()
    private let focusBoxView = UIImageView()
    private let focusEyeView = UIImageView()
    private let permissionView = UIView()
    private let permissionLabel = UILabel()
    private let permissionButton = BeveledButton()
    private let captureBarView = UIImageView()
    private let bottomFillView = UIView()
    private let filterPicker = FilterPickerView()

    private let cancelButton = UIButton(type: .custom)
    private let gridButton = UIButton(type: .custom)
    private let flashButton = UIButton(type: .custom)
    private let switchCameraButton = UIButton(type: .custom)
    private let captureButton = UIButton(type: .custom)
    private let libraryButton = UIButton(type: .custom)
    private let rejectButton = UIButton(type: .custom)
    private let acceptButton = UIButton(type: .custom)
    private let toggleFiltersButton = UIButton(type: .custom)
    private let reviewButtonsStack = UIStackView()

    private var filterPickerHeightConstraint: NSLayoutConstraint?
    private var isFilterPickerVisible = true
    private var pendingCapturedBaseImage: UIImage?
    private var selectedFilter: InstagramFilterType = .normal
    private var reviewRenderID = UUID()

    override func viewDidLoad() {
        super.viewDidLoad()
        InstagramFilter.shared.preloadAllFilters()
        setupUI()
        filterPicker.delegate = self
        filterPicker.selectFilter(selectedFilterSnapshot())
        checkCameraPermission()
        updateLibraryButtonImage()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        tabBarController?.tabBar.isHidden = true
        startSessionIfNeeded()
        updateLibraryButtonImage()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)

        if tabBarController?.selectedViewController !== navigationController {
            tabBarController?.tabBar.isHidden = false
        }

        sessionQueue.async { [weak self] in
            self?.captureSession?.stopRunning()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = previewContainerView.bounds
        previewLayer?.connection?.videoOrientation = .portrait
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        .portrait
    }

    private func setupUI() {
        view.backgroundColor = .black

        topToolbarView.translatesAutoresizingMaskIntoConstraints = false
        topToolbarView.isUserInteractionEnabled = true
        topToolbarView.contentMode = .scaleToFill
        topToolbarView.image = UIImage(named: "glCameraToolbar")?.resizableImage(
            withCapInsets: UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20),
            resizingMode: .stretch
        )
        view.addSubview(topToolbarView)

        previewContainerView.translatesAutoresizingMaskIntoConstraints = false
        previewContainerView.backgroundColor = .black
        previewContainerView.clipsToBounds = true
        view.addSubview(previewContainerView)

        previewShadowView.translatesAutoresizingMaskIntoConstraints = false
        previewShadowView.image = UIImage(named: "glCameraVideoDropShadow")
        previewShadowView.contentMode = .scaleToFill
        previewShadowView.alpha = 0.20
        previewContainerView.addSubview(previewShadowView)

        reviewImageView.translatesAutoresizingMaskIntoConstraints = false
        reviewImageView.contentMode = .scaleAspectFill
        reviewImageView.clipsToBounds = true
        reviewImageView.backgroundColor = .black
        reviewImageView.isHidden = true
        previewContainerView.addSubview(reviewImageView)

        reviewTrayView.translatesAutoresizingMaskIntoConstraints = false
        reviewTrayView.contentMode = .scaleToFill
        reviewTrayView.image = UIImage(named: "glCameraTray")?.resizableImage(
            withCapInsets: UIEdgeInsets(top: 8, left: 20, bottom: 8, right: 20),
            resizingMode: .stretch
        )
        reviewTrayView.isHidden = true
        previewContainerView.addSubview(reviewTrayView)

        gridOverlayView.translatesAutoresizingMaskIntoConstraints = false
        gridOverlayView.isHidden = true
        previewContainerView.addSubview(gridOverlayView)

        focusBoxView.frame = CGRect(x: 0, y: 0, width: 65, height: 65)
        focusBoxView.image = UIImage(named: "glCameraFocusBox")
        focusBoxView.contentMode = .scaleAspectFit
        focusBoxView.alpha = 0
        previewContainerView.addSubview(focusBoxView)

        focusEyeView.frame = CGRect(x: 0, y: 0, width: 30, height: 21)
        focusEyeView.image = UIImage(named: "glCameraEye")
        focusEyeView.contentMode = .scaleAspectFit
        focusEyeView.alpha = 0
        previewContainerView.addSubview(focusEyeView)

        permissionView.translatesAutoresizingMaskIntoConstraints = false
        permissionView.backgroundColor = UIColor(white: 0.08, alpha: 0.94)
        permissionView.isHidden = true
        previewContainerView.addSubview(permissionView)

        let permissionIconView = UIImageView()
        permissionIconView.translatesAutoresizingMaskIntoConstraints = false
        permissionIconView.image = UIImage(named: "cameraConfigureCamera")
        permissionIconView.contentMode = .scaleAspectFit
        permissionView.addSubview(permissionIconView)

        permissionLabel.translatesAutoresizingMaskIntoConstraints = false
        permissionLabel.text = "Camera access is required\nto take photos"
        permissionLabel.numberOfLines = 0
        permissionLabel.textAlignment = .center
        permissionLabel.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        permissionLabel.textColor = UIColor(white: 0.82, alpha: 1.0)
        permissionView.addSubview(permissionLabel)

        permissionButton.translatesAutoresizingMaskIntoConstraints = false
        permissionButton.setTitle("Enable Camera", for: .normal)
        permissionButton.gradientColors = [
            UIColor(red: 0.35, green: 0.58, blue: 0.82, alpha: 1.0),
            UIColor(red: 0.18, green: 0.38, blue: 0.60, alpha: 1.0)
        ]
        permissionButton.layer.cornerRadius = SkeuomorphicTheme.mediumCornerRadius
        permissionButton.addTarget(self, action: #selector(enableCameraTapped), for: .touchUpInside)
        permissionView.addSubview(permissionButton)

        captureBarView.translatesAutoresizingMaskIntoConstraints = false
        captureBarView.isUserInteractionEnabled = true
        captureBarView.contentMode = .scaleToFill
        captureBarView.image = UIImage(named: "glCameraCaptureBar")?.resizableImage(
            withCapInsets: UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20),
            resizingMode: .stretch
        )
        view.addSubview(captureBarView)

        bottomFillView.translatesAutoresizingMaskIntoConstraints = false
        bottomFillView.backgroundColor = .black
        view.addSubview(bottomFillView)

        filterPicker.translatesAutoresizingMaskIntoConstraints = false
        bottomFillView.addSubview(filterPicker)

        let focusTapGesture = UITapGestureRecognizer(target: self, action: #selector(handlePreviewTap(_:)))
        previewContainerView.addGestureRecognizer(focusTapGesture)

        configureToolbarButtons()
        configureCaptureBarButtons()

        NSLayoutConstraint.activate([
            topToolbarView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            topToolbarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topToolbarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topToolbarView.heightAnchor.constraint(equalToConstant: 50),

            previewContainerView.topAnchor.constraint(equalTo: topToolbarView.bottomAnchor),
            previewContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            previewContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            previewContainerView.heightAnchor.constraint(equalTo: previewContainerView.widthAnchor),

            previewShadowView.topAnchor.constraint(equalTo: previewContainerView.topAnchor),
            previewShadowView.leadingAnchor.constraint(equalTo: previewContainerView.leadingAnchor),
            previewShadowView.trailingAnchor.constraint(equalTo: previewContainerView.trailingAnchor),
            previewShadowView.bottomAnchor.constraint(equalTo: previewContainerView.bottomAnchor),

            reviewImageView.topAnchor.constraint(equalTo: previewContainerView.topAnchor),
            reviewImageView.leadingAnchor.constraint(equalTo: previewContainerView.leadingAnchor),
            reviewImageView.trailingAnchor.constraint(equalTo: previewContainerView.trailingAnchor),
            reviewImageView.bottomAnchor.constraint(equalTo: previewContainerView.bottomAnchor),

            reviewTrayView.leadingAnchor.constraint(equalTo: previewContainerView.leadingAnchor),
            reviewTrayView.trailingAnchor.constraint(equalTo: previewContainerView.trailingAnchor),
            reviewTrayView.bottomAnchor.constraint(equalTo: previewContainerView.bottomAnchor),
            reviewTrayView.heightAnchor.constraint(equalToConstant: 29),

            gridOverlayView.topAnchor.constraint(equalTo: previewContainerView.topAnchor),
            gridOverlayView.leadingAnchor.constraint(equalTo: previewContainerView.leadingAnchor),
            gridOverlayView.trailingAnchor.constraint(equalTo: previewContainerView.trailingAnchor),
            gridOverlayView.bottomAnchor.constraint(equalTo: previewContainerView.bottomAnchor),

            permissionView.topAnchor.constraint(equalTo: previewContainerView.topAnchor),
            permissionView.leadingAnchor.constraint(equalTo: previewContainerView.leadingAnchor),
            permissionView.trailingAnchor.constraint(equalTo: previewContainerView.trailingAnchor),
            permissionView.bottomAnchor.constraint(equalTo: previewContainerView.bottomAnchor),

            permissionIconView.centerXAnchor.constraint(equalTo: permissionView.centerXAnchor),
            permissionIconView.centerYAnchor.constraint(equalTo: permissionView.centerYAnchor, constant: -58),
            permissionIconView.widthAnchor.constraint(equalToConstant: 44),
            permissionIconView.heightAnchor.constraint(equalToConstant: 44),

            permissionLabel.topAnchor.constraint(equalTo: permissionIconView.bottomAnchor, constant: 18),
            permissionLabel.centerXAnchor.constraint(equalTo: permissionView.centerXAnchor),

            permissionButton.topAnchor.constraint(equalTo: permissionLabel.bottomAnchor, constant: 20),
            permissionButton.centerXAnchor.constraint(equalTo: permissionView.centerXAnchor),
            permissionButton.widthAnchor.constraint(equalToConstant: 180),
            permissionButton.heightAnchor.constraint(equalToConstant: 42),

            captureBarView.topAnchor.constraint(equalTo: previewContainerView.bottomAnchor),
            captureBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            captureBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            captureBarView.heightAnchor.constraint(equalToConstant: 54),

            bottomFillView.topAnchor.constraint(equalTo: captureBarView.bottomAnchor),
            bottomFillView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomFillView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomFillView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            filterPicker.topAnchor.constraint(equalTo: bottomFillView.topAnchor),
            filterPicker.leadingAnchor.constraint(equalTo: bottomFillView.leadingAnchor),
            filterPicker.trailingAnchor.constraint(equalTo: bottomFillView.trailingAnchor),
        ])

        filterPickerHeightConstraint = filterPicker.heightAnchor.constraint(equalToConstant: 96)
        filterPickerHeightConstraint?.isActive = true

        updateGridButtonAppearance()
        updateFlashButtonAppearance()
        updateFilterToggleAppearance()
    }

    private func configureToolbarButtons() {
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.setImage(UIImage(named: "glCameraIconCancel"), for: .normal)
        cancelButton.imageView?.contentMode = .scaleAspectFit
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        topToolbarView.addSubview(cancelButton)

        gridButton.translatesAutoresizingMaskIntoConstraints = false
        gridButton.imageView?.contentMode = .scaleAspectFit
        gridButton.addTarget(self, action: #selector(toggleGrid), for: .touchUpInside)

        flashButton.translatesAutoresizingMaskIntoConstraints = false
        flashButton.imageView?.contentMode = .scaleAspectFit
        flashButton.addTarget(self, action: #selector(toggleFlash), for: .touchUpInside)

        switchCameraButton.translatesAutoresizingMaskIntoConstraints = false
        switchCameraButton.setImage(UIImage(named: "glCameraIconFrontBack"), for: .normal)
        switchCameraButton.imageView?.contentMode = .scaleAspectFit
        switchCameraButton.addTarget(self, action: #selector(switchCamera), for: .touchUpInside)

        let trailingStack = UIStackView(arrangedSubviews: [gridButton, flashButton, switchCameraButton])
        trailingStack.translatesAutoresizingMaskIntoConstraints = false
        trailingStack.axis = .horizontal
        trailingStack.alignment = .center
        trailingStack.spacing = 4
        topToolbarView.addSubview(trailingStack)

        [cancelButton, gridButton, flashButton, switchCameraButton].forEach { button in
            button.contentHorizontalAlignment = .center
            button.contentVerticalAlignment = .center
        }

        NSLayoutConstraint.activate([
            cancelButton.leadingAnchor.constraint(equalTo: topToolbarView.leadingAnchor, constant: 10),
            cancelButton.centerYAnchor.constraint(equalTo: topToolbarView.centerYAnchor),
            cancelButton.widthAnchor.constraint(equalToConstant: 44),
            cancelButton.heightAnchor.constraint(equalToConstant: 44),

            trailingStack.trailingAnchor.constraint(equalTo: topToolbarView.trailingAnchor, constant: -8),
            trailingStack.centerYAnchor.constraint(equalTo: topToolbarView.centerYAnchor),

            gridButton.widthAnchor.constraint(equalToConstant: 44),
            gridButton.heightAnchor.constraint(equalToConstant: 44),
            flashButton.widthAnchor.constraint(equalToConstant: 44),
            flashButton.heightAnchor.constraint(equalToConstant: 44),
            switchCameraButton.widthAnchor.constraint(equalToConstant: 44),
            switchCameraButton.heightAnchor.constraint(equalToConstant: 44),
        ])
    }

    private func configureCaptureBarButtons() {
        libraryButton.translatesAutoresizingMaskIntoConstraints = false
        libraryButton.clipsToBounds = true
        libraryButton.layer.cornerRadius = 2
        libraryButton.layer.borderWidth = 1
        libraryButton.layer.borderColor = UIColor.white.withAlphaComponent(0.30).cgColor
        libraryButton.imageView?.contentMode = .scaleAspectFill
        libraryButton.addTarget(self, action: #selector(openLibrary), for: .touchUpInside)
        captureBarView.addSubview(libraryButton)

        captureButton.translatesAutoresizingMaskIntoConstraints = false
        captureButton.setBackgroundImage(UIImage(named: "glCameraCaptureButton"), for: .normal)
        captureButton.setBackgroundImage(UIImage(named: "glCameraCaptureButtonPressed"), for: .highlighted)
        captureButton.addTarget(self, action: #selector(capturePhoto), for: .touchUpInside)
        captureBarView.addSubview(captureButton)

        toggleFiltersButton.translatesAutoresizingMaskIntoConstraints = false
        toggleFiltersButton.imageView?.contentMode = .scaleAspectFit
        toggleFiltersButton.addTarget(self, action: #selector(toggleFiltersTray), for: .touchUpInside)
        captureBarView.addSubview(toggleFiltersButton)

        rejectButton.translatesAutoresizingMaskIntoConstraints = false
        rejectButton.setImage(UIImage(named: "glCameraReject"), for: .normal)
        rejectButton.setImage(UIImage(named: "glCameraRejectDisabled"), for: .disabled)
        rejectButton.imageView?.contentMode = .scaleAspectFit
        rejectButton.addTarget(self, action: #selector(rejectReviewTapped), for: .touchUpInside)

        acceptButton.translatesAutoresizingMaskIntoConstraints = false
        acceptButton.setImage(UIImage(named: "glCameraAccept"), for: .normal)
        acceptButton.setImage(UIImage(named: "glCameraAcceptDisabled"), for: .disabled)
        acceptButton.imageView?.contentMode = .scaleAspectFit
        acceptButton.addTarget(self, action: #selector(acceptReviewTapped), for: .touchUpInside)

        reviewButtonsStack.translatesAutoresizingMaskIntoConstraints = false
        reviewButtonsStack.axis = .horizontal
        reviewButtonsStack.alignment = .center
        reviewButtonsStack.spacing = 86
        reviewButtonsStack.isHidden = true
        reviewButtonsStack.addArrangedSubview(rejectButton)
        reviewButtonsStack.addArrangedSubview(acceptButton)
        captureBarView.addSubview(reviewButtonsStack)

        NSLayoutConstraint.activate([
            libraryButton.leadingAnchor.constraint(equalTo: captureBarView.leadingAnchor, constant: 10),
            libraryButton.centerYAnchor.constraint(equalTo: captureBarView.centerYAnchor),
            libraryButton.widthAnchor.constraint(equalToConstant: 40),
            libraryButton.heightAnchor.constraint(equalToConstant: 40),

            captureButton.centerXAnchor.constraint(equalTo: captureBarView.centerXAnchor),
            captureButton.centerYAnchor.constraint(equalTo: captureBarView.centerYAnchor),
            captureButton.widthAnchor.constraint(equalToConstant: 100),
            captureButton.heightAnchor.constraint(equalToConstant: 41),

            toggleFiltersButton.trailingAnchor.constraint(equalTo: captureBarView.trailingAnchor, constant: -10),
            toggleFiltersButton.centerYAnchor.constraint(equalTo: captureBarView.centerYAnchor),
            toggleFiltersButton.widthAnchor.constraint(equalToConstant: 40),
            toggleFiltersButton.heightAnchor.constraint(equalToConstant: 40),

            reviewButtonsStack.centerXAnchor.constraint(equalTo: captureBarView.centerXAnchor),
            reviewButtonsStack.centerYAnchor.constraint(equalTo: captureBarView.centerYAnchor),
            rejectButton.widthAnchor.constraint(equalToConstant: 40),
            rejectButton.heightAnchor.constraint(equalToConstant: 40),
            acceptButton.widthAnchor.constraint(equalToConstant: 40),
            acceptButton.heightAnchor.constraint(equalToConstant: 40),
        ])
    }

    private func checkCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            permissionView.isHidden = true
            captureButton.isEnabled = true
            setupCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    if granted {
                        self.permissionView.isHidden = true
                        self.captureButton.isEnabled = true
                        self.setupCamera()
                    } else {
                        self.showPermissionDenied()
                    }
                }
            }
        case .denied, .restricted:
            showPermissionDenied()
        @unknown default:
            showPermissionDenied()
        }
    }

    private func showPermissionDenied() {
        permissionView.isHidden = false
        captureButton.isEnabled = false
        gridButton.isHidden = true
        flashButton.isHidden = true
        switchCameraButton.isHidden = true
    }

    @objc private func enableCameraTapped() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        if status == .notDetermined {
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    if granted {
                        self.permissionView.isHidden = true
                        self.captureButton.isEnabled = true
                        self.gridButton.isHidden = false
                        self.flashButton.isHidden = false
                        self.switchCameraButton.isHidden = false
                        self.setupCamera()
                    }
                }
            }
        } else if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    private func setupCamera() {
        sessionQueue.async { [weak self] in
            self?.configureSession()
        }
    }

    private func configureSession() {
        let session = AVCaptureSession()
        session.beginConfiguration()
        session.sessionPreset = .photo

        guard let camera = getCamera(position: currentCameraPosition),
              let input = try? AVCaptureDeviceInput(device: camera) else {
            session.commitConfiguration()
            return
        }

        if session.canAddInput(input) {
            session.addInput(input)
        }

        let output = AVCapturePhotoOutput()
        if session.canAddOutput(output) {
            session.addOutput(output)
        }

        session.commitConfiguration()

        photoOutput = output
        captureSession = session

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            let layer = AVCaptureVideoPreviewLayer(session: session)
            layer.videoGravity = .resizeAspectFill
            layer.frame = self.previewContainerView.bounds
            self.previewContainerView.layer.insertSublayer(layer, at: 0)
            self.previewLayer = layer
            self.updatePreviewConnection()
        }

        updatePreviewConnection()

        session.startRunning()

        DispatchQueue.main.async { [weak self] in
            self?.updateFlashButtonAppearance()
        }
    }

    private func startSessionIfNeeded() {
        sessionQueue.async { [weak self] in
            guard let self = self, let session = self.captureSession else { return }
            if !session.isRunning {
                session.startRunning()
            }
        }
    }

    private func getCamera(position: AVCaptureDevice.Position) -> AVCaptureDevice? {
        AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera],
            mediaType: .video,
            position: position
        ).devices.first
    }

    private func updatePreviewConnection() {
        previewLayer?.frame = previewContainerView.bounds
        previewLayer?.connection?.videoOrientation = .portrait
        previewLayer?.connection?.automaticallyAdjustsVideoMirroring = false
        previewLayer?.connection?.isVideoMirrored = currentCameraPosition == .front

        if let photoConnection = photoOutput?.connection(with: .video) {
            photoConnection.videoOrientation = .portrait
        }
    }

    private func updateGridButtonAppearance() {
        let imageName = isGridVisible ? "glCameraHud" : "glCameraHudOff"
        gridButton.setImage(UIImage(named: imageName), for: .normal)
        gridButton.alpha = isGridVisible ? 1.0 : 0.85
    }

    private func updateFlashButtonAppearance() {
        let hasFlash = getCamera(position: currentCameraPosition)?.hasFlash ?? false
        flashButton.isEnabled = hasFlash
        flashButton.alpha = hasFlash ? 1.0 : 0.35

        let imageName: String
        switch flashMode {
        case .off:
            imageName = hasFlash ? "glCameraIconFlashOff" : "glCameraIconFlash"
        case .on:
            imageName = "glCameraIconFlashOn"
        case .auto:
            imageName = "glCameraIconFlashAuto"
        @unknown default:
            imageName = "glCameraIconFlashOff"
        }

        flashButton.setImage(UIImage(named: imageName), for: .normal)
    }

    private func updateLibraryButtonImage() {
        let authorization = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        guard authorization == .authorized || authorization == .limited else {
            applyFallbackLibraryArt()
            return
        }

        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        options.fetchLimit = 1
        let assets = PHAsset.fetchAssets(with: .image, options: options)

        guard let asset = assets.firstObject else {
            applyFallbackLibraryArt()
            return
        }

        let requestOptions = PHImageRequestOptions()
        requestOptions.isSynchronous = false
        requestOptions.deliveryMode = .fastFormat
        requestOptions.resizeMode = .exact
        requestOptions.isNetworkAccessAllowed = false

        imageManager.requestImage(
            for: asset,
            targetSize: CGSize(width: 80, height: 80),
            contentMode: .aspectFill,
            options: requestOptions
        ) { [weak self] image, _ in
            guard let self = self, let image = image else {
                self?.applyFallbackLibraryArt()
                return
            }

            self.libraryButton.imageView?.contentMode = .scaleAspectFill
            self.libraryButton.setBackgroundImage(image, for: .normal)
            self.libraryButton.setImage(nil, for: .normal)
            self.libraryButton.backgroundColor = .clear
        }
    }

    private func applyFallbackLibraryArt() {
        libraryButton.imageView?.contentMode = .scaleAspectFit
        libraryButton.setBackgroundImage(nil, for: .normal)
        libraryButton.setImage(UIImage(named: "glCameraLibrary"), for: .normal)
        libraryButton.backgroundColor = UIColor(white: 0.08, alpha: 1.0)
    }

    private func selectedFilterSnapshot() -> InstagramFilterType {
        filterStateLock.lock()
        let filter = selectedFilter
        filterStateLock.unlock()
        return filter
    }

    private func setSelectedFilter(_ filter: InstagramFilterType, syncPicker: Bool = true) {
        filterStateLock.lock()
        selectedFilter = filter
        filterStateLock.unlock()

        if syncPicker {
            filterPicker.selectFilter(filter)
        }

        if let pendingCapturedBaseImage {
            renderReviewImage(from: pendingCapturedBaseImage)
        }
    }

    private func updateFilterToggleAppearance() {
        let imageName = isFilterPickerVisible ? "glCameraHideFilters" : "glCameraShowFilters"
        toggleFiltersButton.setImage(UIImage(named: imageName), for: .normal)
        toggleFiltersButton.alpha = 1.0
    }

    private func setReviewMode(_ enabled: Bool, image: UIImage? = nil, baseImage: UIImage? = nil, resumeSession: Bool = true) {
        pendingCapturedBaseImage = enabled ? baseImage : nil
        reviewImageView.image = image
        reviewImageView.isHidden = !enabled
        reviewTrayView.isHidden = !enabled
        reviewButtonsStack.isHidden = !enabled

        libraryButton.isHidden = enabled
        captureButton.isHidden = enabled

        gridButton.isEnabled = !enabled
        flashButton.isEnabled = !enabled
        switchCameraButton.isEnabled = !enabled
        flashButton.alpha = enabled ? 0.35 : flashButton.alpha
        switchCameraButton.alpha = enabled ? 0.35 : 1.0
        gridButton.alpha = enabled ? 0.35 : gridButton.alpha

        rejectButton.isEnabled = enabled
        acceptButton.isEnabled = enabled

        if enabled {
            reviewImageView.alpha = 0
            reviewTrayView.alpha = 0
            UIView.animate(withDuration: 0.18) {
                self.reviewImageView.alpha = 1.0
                self.reviewTrayView.alpha = 1.0
            }
            sessionQueue.async { [weak self] in
                self?.captureSession?.stopRunning()
            }
        } else if resumeSession {
            reviewRenderID = UUID()
            reviewImageView.alpha = 1.0
            reviewTrayView.alpha = 1.0
            updateGridButtonAppearance()
            updateFlashButtonAppearance()
            startSessionIfNeeded()
        } else {
            reviewRenderID = UUID()
            reviewImageView.alpha = 1.0
            reviewTrayView.alpha = 1.0
            updateGridButtonAppearance()
            updateFlashButtonAppearance()
        }
    }

    private func renderReviewImage(from baseImage: UIImage) {
        let renderID = UUID()
        reviewRenderID = renderID
        let filter = selectedFilterSnapshot()

        rejectButton.isEnabled = false
        acceptButton.isEnabled = false

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            let rendered = filter == .normal
                ? baseImage
                : InstagramFilter.shared.applyToUIImage(filter: filter, to: baseImage)

            DispatchQueue.main.async {
                guard self.reviewRenderID == renderID, self.pendingCapturedBaseImage != nil else { return }
                self.reviewImageView.image = rendered
                self.rejectButton.isEnabled = true
                self.acceptButton.isEnabled = true
            }
        }
    }

    private func showFocusIndicator(at point: CGPoint) {
        focusBoxView.center = point
        focusEyeView.center = CGPoint(
            x: point.x,
            y: max(18, point.y - 34)
        )

        focusBoxView.transform = CGAffineTransform(scaleX: 1.18, y: 1.18)
        focusBoxView.alpha = 0
        focusEyeView.alpha = 0

        UIView.animate(withDuration: 0.18, delay: 0, options: [.curveEaseOut]) {
            self.focusBoxView.transform = .identity
            self.focusBoxView.alpha = 1.0
            self.focusEyeView.alpha = 0.92
        } completion: { _ in
            UIView.animate(withDuration: 0.28, delay: 0.65, options: [.curveEaseIn]) {
                self.focusBoxView.alpha = 0
                self.focusEyeView.alpha = 0
            }
        }
    }

    private func focusCamera(at point: CGPoint) {
        guard let device = (captureSession?.inputs.first as? AVCaptureDeviceInput)?.device else { return }

        do {
            try device.lockForConfiguration()
            defer { device.unlockForConfiguration() }

            if device.isFocusPointOfInterestSupported {
                device.focusPointOfInterest = point
                if device.isFocusModeSupported(.autoFocus) {
                    device.focusMode = .autoFocus
                }
            }

            if device.isExposurePointOfInterestSupported {
                device.exposurePointOfInterest = point
                if device.isExposureModeSupported(.continuousAutoExposure) {
                    device.exposureMode = .continuousAutoExposure
                }
            }

            device.isSubjectAreaChangeMonitoringEnabled = true
        } catch {
            return
        }
    }

    @objc private func cancelTapped() {
        tabBarController?.tabBar.isHidden = false
        if let tabBarController = tabBarController {
            tabBarController.selectedIndex = 0
        } else {
            navigationController?.popViewController(animated: true)
        }
    }

    @objc private func toggleFiltersTray() {
        isFilterPickerVisible.toggle()
        updateFilterToggleAppearance()

        if isFilterPickerVisible {
            filterPicker.isHidden = false
        }

        UIView.animate(withDuration: 0.2, animations: {
            self.filterPickerHeightConstraint?.constant = self.isFilterPickerVisible ? 96 : 0
            self.filterPicker.alpha = self.isFilterPickerVisible ? 1.0 : 0.0
            self.view.layoutIfNeeded()
        }, completion: { _ in
            self.filterPicker.isHidden = !self.isFilterPickerVisible
        })
    }

    @objc private func toggleGrid() {
        guard pendingCapturedBaseImage == nil else { return }
        isGridVisible.toggle()
        gridOverlayView.isHidden = !isGridVisible
        updateGridButtonAppearance()
    }

    @objc private func toggleFlash() {
        guard pendingCapturedBaseImage == nil else { return }
        guard getCamera(position: currentCameraPosition)?.hasFlash == true else { return }

        switch flashMode {
        case .off:
            flashMode = .on
        case .on:
            flashMode = .auto
        case .auto:
            flashMode = .off
        @unknown default:
            flashMode = .off
        }

        updateFlashButtonAppearance()
    }

    @objc private func switchCamera() {
        guard pendingCapturedBaseImage == nil else { return }
        sessionQueue.async { [weak self] in
            guard let self = self, let session = self.captureSession else { return }

            session.beginConfiguration()

            if let currentInput = session.inputs.first as? AVCaptureDeviceInput {
                session.removeInput(currentInput)
            }

            currentCameraPosition = currentCameraPosition == .back ? .front : .back

            guard let newCamera = getCamera(position: currentCameraPosition),
                  let newInput = try? AVCaptureDeviceInput(device: newCamera) else {
                session.commitConfiguration()
                return
            }

            if session.canAddInput(newInput) {
                session.addInput(newInput)
            }

            if let photoConnection = self.photoOutput?.connection(with: .video) {
                photoConnection.videoOrientation = .portrait
            }

            session.commitConfiguration()

            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                if self.currentCameraPosition == .front {
                    self.flashMode = .off
                }
                self.updatePreviewConnection()
                self.updateFlashButtonAppearance()
                UIView.animate(withDuration: 0.25) {
                    self.switchCameraButton.transform = self.switchCameraButton.transform.rotated(by: .pi)
                }
            }
        }
    }

    @objc private func capturePhoto() {
        guard pendingCapturedBaseImage == nil else { return }
        guard let photoOutput = photoOutput, captureButton.isEnabled else { return }

        let settings = AVCapturePhotoSettings()
        if let camera = getCamera(position: currentCameraPosition), camera.hasFlash {
            settings.flashMode = flashMode
        }

        let flashOverlay = UIView(frame: previewContainerView.bounds)
        flashOverlay.backgroundColor = .white
        flashOverlay.alpha = 0
        previewContainerView.addSubview(flashOverlay)

        UIView.animate(withDuration: 0.05, animations: {
            flashOverlay.alpha = 0.65
        }) { _ in
            UIView.animate(withDuration: 0.16, animations: {
                flashOverlay.alpha = 0
            }) { _ in
                flashOverlay.removeFromSuperview()
            }
        }

        photoOutput.capturePhoto(with: settings, delegate: self)
    }

    @objc private func openLibrary() {
        guard pendingCapturedBaseImage == nil else { return }
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = self
        picker.allowsEditing = false
        present(picker, animated: true)
    }

    @objc private func rejectReviewTapped() {
        setReviewMode(false)
    }

    @objc private func acceptReviewTapped() {
        guard let image = pendingCapturedBaseImage else { return }
        acceptButton.isEnabled = false
        rejectButton.isEnabled = false
        setReviewMode(false, resumeSession: false)
        presentEditController(with: image, initialFilter: selectedFilterSnapshot())
    }

    @objc private func handlePreviewTap(_ gesture: UITapGestureRecognizer) {
        guard permissionView.isHidden, pendingCapturedBaseImage == nil else { return }
        let point = gesture.location(in: previewContainerView)
        showFocusIndicator(at: point)

        guard let previewLayer = previewLayer else { return }
        let convertedPoint = previewLayer.captureDevicePointConverted(fromLayerPoint: point)
        sessionQueue.async { [weak self] in
            self?.focusCamera(at: convertedPoint)
        }
    }

    private func navigateToEdit(with image: UIImage) {
        let preparedImage = prepareImageForInstagram(from: image, shortSide: 1080)
        presentEditController(with: preparedImage, initialFilter: selectedFilterSnapshot())
    }

    private func presentEditController(with preparedImage: UIImage, initialFilter: InstagramFilterType) {
        let editViewController = PhotoEditViewController(image: preparedImage, initialFilter: initialFilter)
        editViewController.delegate = self
        editViewController.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(editViewController, animated: true)
    }

    private func prepareImageForInstagram(from image: UIImage, shortSide: CGFloat) -> UIImage {
        let normalized = normalizedImage(image)
        guard normalized.size.width > 0, normalized.size.height > 0 else { return normalized }

        let targetSide = max(1, Int(shortSide.rounded()))
        let scale = shortSide / min(normalized.size.width, normalized.size.height)
        let resizedSize = CGSize(
            width: (normalized.size.width * scale).rounded(),
            height: (normalized.size.height * scale).rounded()
        )

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1.0
        format.opaque = true
        let resized = UIGraphicsImageRenderer(size: resizedSize, format: format).image { _ in
            normalized.draw(in: CGRect(origin: .zero, size: resizedSize))
        }

        guard let resizedCGImage = resized.cgImage else { return normalized }
        let x = max(0, (resizedCGImage.width - targetSide) / 2)
        let y = max(0, (resizedCGImage.height - targetSide) / 2)
        let cropRect = CGRect(x: x, y: y, width: targetSide, height: targetSide)
        guard let cropped = resizedCGImage.cropping(to: cropRect) else { return resized }
        return UIImage(cgImage: cropped, scale: 1.0, orientation: .up)
    }

    private func normalizedImage(_ image: UIImage) -> UIImage {
        guard image.imageOrientation != .up else { return image }
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        return UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
    }
}

extension CameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard error == nil,
              let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            return
        }

        let preparedImage = prepareImageForInstagram(from: image, shortSide: 1080)
        DispatchQueue.main.async { [weak self] in
            self?.filterPicker.setSourceImage(preparedImage)
            self?.setReviewMode(true, image: preparedImage, baseImage: preparedImage)
            self?.renderReviewImage(from: preparedImage)
        }
    }
}

extension CameraViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true) { [weak self] in
            self?.updateLibraryButtonImage()
            if let image = info[.originalImage] as? UIImage {
                self?.navigateToEdit(with: image)
            }
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true) { [weak self] in
            self?.updateLibraryButtonImage()
        }
    }
}

extension CameraViewController: PhotoEditViewControllerDelegate {
    func photoEditViewControllerDidCancel(_ controller: PhotoEditViewController) {
        navigationController?.popViewController(animated: true)
    }

    func photoEditViewController(_ controller: PhotoEditViewController, didFinishWith image: UIImage, filter: InstagramFilterType) {
        setSelectedFilter(filter)
        navigationController?.popToViewController(self, animated: true)
        updateLibraryButtonImage()
    }
}

extension CameraViewController: FilterPickerViewDelegate {
    func filterPickerView(_ picker: FilterPickerView, didSelectFilter filter: InstagramFilterType) {
        setSelectedFilter(filter, syncPicker: false)
    }
}
