import UIKit

class ExploreViewController: UIViewController {

    private let searchBarContainer = InnerShadowView()
    private let searchTextField = UITextField()
    private var collectionView: UICollectionView!
    private let placeholderColors = PlaceholderData.photoGridColors
    private var placeholderImageURLs: [String] = []
    private var placeholderSeed = UUID().uuidString
    private var isAppendingPlaceholderBatch = false
    private var exploreItems: [MediaItem] = []
    private var isUsingPlaceholder = true
    private let placeholderBatchSize = 48
    private let placeholderPrefetchThreshold = 18

    override func viewDidLoad() {
        super.viewDidLoad()
        resetPlaceholderFeed()
        setupNavigationBar()
        setupSearchBar()
        setupCollectionView()
        setupBackground()
        loadExplore()
    }

    private func setupNavigationBar() {
        let titleLabel = EmbossedLabel()
        titleLabel.text = "EXPLORE"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textColor = .white
        titleLabel.embossStyle = .raised
        titleLabel.sizeToFit()
        navigationItem.titleView = titleLabel

        let refreshButton = UIBarButtonItem(
            image: UIImage(systemName: "arrow.clockwise", withConfiguration: UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)),
            style: .plain,
            target: self,
            action: #selector(refreshTapped)
        )
        refreshButton.tintColor = .white
        navigationItem.rightBarButtonItem = refreshButton
    }

    @objc private func refreshTapped() {
        exploreItems = []
        resetPlaceholderFeed()
        collectionView.reloadData()
        loadExplore()
    }

    private func setupBackground() {
        let texturedBg = TexturedView()
        texturedBg.baseColor = SkeuomorphicTheme.contentCream
        texturedBg.textureOpacity = 0.03
        texturedBg.frame = view.bounds
        texturedBg.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.insertSubview(texturedBg, at: 0)
    }

    private func setupSearchBar() {
        searchBarContainer.translatesAutoresizingMaskIntoConstraints = false
        searchBarContainer.backgroundColor = UIColor(white: 0.92, alpha: 1.0)
        searchBarContainer.layer.cornerRadius = SkeuomorphicTheme.mediumCornerRadius
        searchBarContainer.layer.borderWidth = SkeuomorphicTheme.standardBorder
        searchBarContainer.layer.borderColor = UIColor(white: 0.72, alpha: 1.0).cgColor
        searchBarContainer.shadowColor = .black
        searchBarContainer.shadowOpacity = 0.20
        searchBarContainer.shadowRadius = 2.5
        searchBarContainer.shadowOffset = CGSize(width: 0, height: 2)
        searchBarContainer.innerCornerRadius = SkeuomorphicTheme.mediumCornerRadius
        view.addSubview(searchBarContainer)

        searchTextField.translatesAutoresizingMaskIntoConstraints = false
        searchTextField.placeholder = "Search users and hashtags"
        searchTextField.font = UIFont.systemFont(ofSize: 14)
        searchTextField.textColor = SkeuomorphicTheme.darkText
        searchTextField.backgroundColor = .clear
        searchTextField.borderStyle = .none

        let searchIcon = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        searchIcon.tintColor = SkeuomorphicTheme.grayText
        searchIcon.contentMode = .scaleAspectFit
        searchIcon.frame = CGRect(x: 0, y: 0, width: 28, height: 18)
        searchTextField.leftView = searchIcon
        searchTextField.leftViewMode = .always

        searchBarContainer.addSubview(searchTextField)

        NSLayoutConstraint.activate([
            searchBarContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            searchBarContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            searchBarContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10),
            searchBarContainer.heightAnchor.constraint(equalToConstant: 34),

            searchTextField.topAnchor.constraint(equalTo: searchBarContainer.topAnchor),
            searchTextField.bottomAnchor.constraint(equalTo: searchBarContainer.bottomAnchor),
            searchTextField.leadingAnchor.constraint(equalTo: searchBarContainer.leadingAnchor, constant: 8),
            searchTextField.trailingAnchor.constraint(equalTo: searchBarContainer.trailingAnchor, constant: -8),
        ])
    }

    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 2
        layout.minimumLineSpacing = 2
        layout.sectionInset = UIEdgeInsets(top: 2, left: 2, bottom: 2, right: 2)

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(ExplorePhotoCell.self, forCellWithReuseIdentifier: ExplorePhotoCell.identifier)
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false

        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: searchBarContainer.bottomAnchor, constant: 8),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    private func loadExplore() {
        guard SessionCredentials.current?.isValid == true else {
            isUsingPlaceholder = true
            collectionView.reloadData()
            return
        }

        InstagramAPIClient.shared.fetchExploreGrid { [weak self] result in
            switch result {
            case .success(let response):
                var items: [MediaItem] = []
                for section in response.sectionalItems ?? [] {
                    if let medias = section.layoutContent?.medias {
                        items.append(contentsOf: medias.compactMap { $0.media })
                    }
                    if let fillItems = section.layoutContent?.fillItems {
                        items.append(contentsOf: fillItems.compactMap { $0.media })
                    }
                    if let oneByTwo = section.layoutContent?.oneByTwoItem?.media {
                        items.append(oneByTwo)
                    }
                    if let twoByTwo = section.layoutContent?.twoByTwoItem?.media {
                        items.append(twoByTwo)
                    }
                }
                // Filter photos only
                let photoItems = items.filter { $0.mediaType == 1 }
                if !photoItems.isEmpty {
                    self?.exploreItems = photoItems
                    self?.isUsingPlaceholder = false
                }
                self?.collectionView.reloadData()
            case .failure:
                self?.isUsingPlaceholder = true
                self?.collectionView.reloadData()
            }
        }
    }

    private func resetPlaceholderFeed() {
        placeholderSeed = UUID().uuidString
        placeholderImageURLs = PlaceholderData.generateExploreImageURLs(
            seed: placeholderSeed,
            startIndex: 0,
            count: placeholderBatchSize
        )
        isAppendingPlaceholderBatch = false
        isUsingPlaceholder = true
    }

    private func appendPlaceholderBatchIfNeeded(visibleIndex: Int) {
        guard isUsingPlaceholder else { return }
        guard visibleIndex >= placeholderImageURLs.count - placeholderPrefetchThreshold else { return }
        guard !isAppendingPlaceholderBatch else { return }

        isAppendingPlaceholderBatch = true

        let startIndex = placeholderImageURLs.count
        let newURLs = PlaceholderData.generateExploreImageURLs(
            seed: placeholderSeed,
            startIndex: startIndex,
            count: placeholderBatchSize
        )
        let endIndex = startIndex + newURLs.count
        let newIndexPaths = (startIndex..<endIndex).map { IndexPath(item: $0, section: 0) }

        placeholderImageURLs.append(contentsOf: newURLs)

        collectionView.performBatchUpdates({
            collectionView.insertItems(at: newIndexPaths)
        }, completion: { [weak self] _ in
            self?.isAppendingPlaceholderBatch = false
        })
    }
}

extension ExploreViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return isUsingPlaceholder ? placeholderImageURLs.count : exploreItems.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ExplorePhotoCell.identifier, for: indexPath) as? ExplorePhotoCell else {
            return UICollectionViewCell()
        }
        if isUsingPlaceholder {
            let colorIndex = indexPath.item % placeholderColors.count
            cell.configure(imageURL: placeholderImageURLs[indexPath.item], placeholderColor: placeholderColors[colorIndex])
        } else {
            let item = exploreItems[indexPath.item]
            let url = ModelAdapter.bestImageURL(from: item.imageVersions2?.candidates, targetWidth: 200)
            cell.configure(imageURL: url)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let spacing: CGFloat = 2
        let totalSpacing = spacing * 4
        let width = (collectionView.bounds.width - totalSpacing) / 3
        return CGSize(width: width, height: width)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard !isUsingPlaceholder else { return }
        let media = exploreItems[indexPath.item]
        let detailVC = PostDetailViewController(mediaItem: media)
        navigationController?.pushViewController(detailVC, animated: true)
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        appendPlaceholderBatchIfNeeded(visibleIndex: indexPath.item)
    }
}

// MARK: - ExplorePhotoCell

class ExplorePhotoCell: UICollectionViewCell {

    static let identifier = "ExplorePhotoCell"

    private let photoImageView = UIImageView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }

    private func setupCell() {
        photoImageView.translatesAutoresizingMaskIntoConstraints = false
        photoImageView.contentMode = .scaleAspectFill
        photoImageView.clipsToBounds = true
        contentView.addSubview(photoImageView)
        NSLayoutConstraint.activate([
            photoImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            photoImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            photoImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            photoImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
        ])

        contentView.layer.shadowColor = UIColor.black.cgColor
        contentView.layer.shadowOpacity = 0.08
        contentView.layer.shadowOffset = CGSize(width: 0, height: 0.5)
        contentView.layer.shadowRadius = 1.0
    }

    func configure(color: UIColor) {
        photoImageView.image = nil
        photoImageView.backgroundColor = color
    }

    func configure(imageURL: String?) {
        photoImageView.backgroundColor = .lightGray
        photoImageView.loadImage(from: imageURL)
    }

    func configure(imageURL: String?, placeholderColor: UIColor) {
        photoImageView.backgroundColor = placeholderColor
        photoImageView.loadImage(from: imageURL)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        photoImageView.cancelImageLoad()
        photoImageView.image = nil
        photoImageView.backgroundColor = .lightGray
    }
}
