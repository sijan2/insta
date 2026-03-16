import UIKit

class ProfileViewController: UIViewController {

    var username: String?

    private var collectionView: UICollectionView!
    private let placeholderColors = PlaceholderData.photoGridColors
    private var profile: PlaceholderData.UserProfile?
    private var userMediaItems: [MediaItem] = []
    private var isUsingPlaceholder = true

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupCollectionView()
        view.backgroundColor = SkeuomorphicTheme.backgroundGray
        loadProfile()
    }

    private func setupNavigationBar() {
        let displayUsername = username ?? PlaceholderData.mainProfile.username
        let titleLabel = EmbossedLabel()
        titleLabel.text = displayUsername
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textColor = .white
        titleLabel.embossStyle = .raised
        titleLabel.sizeToFit()
        navigationItem.titleView = titleLabel

        // Only show gear button on own profile (no username = own profile)
        if username == nil {
            let gearButton = UIBarButtonItem(
                image: UIImage(systemName: "gearshape", withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)),
                style: .plain,
                target: self,
                action: #selector(gearTapped)
            )
            gearButton.tintColor = .white
            navigationItem.rightBarButtonItem = gearButton
        }
    }

    @objc private func gearTapped() {
        let settingsVC = SessionSettingsViewController()
        navigationController?.pushViewController(settingsVC, animated: true)
    }

    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 2
        layout.minimumLineSpacing = 2
        layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 2, right: 0)

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(PhotoGridCell.self, forCellWithReuseIdentifier: PhotoGridCell.identifier)
        collectionView.register(
            ProfileHeaderReusableView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: ProfileHeaderReusableView.identifier
        )
        collectionView.backgroundColor = SkeuomorphicTheme.contentWhite
        collectionView.showsVerticalScrollIndicator = false

        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    private func loadProfile() {
        // Determine which username to load
        let targetUsername: String
        if let username = username {
            targetUsername = username
        } else if let creds = SessionCredentials.current, creds.isValid {
            // For own profile, we need to fetch by user ID - use a placeholder until loaded
            profile = PlaceholderData.mainProfile
            targetUsername = creds.dsUserId
            // Try to get own username from a user info call
            fetchOwnProfile(userId: creds.dsUserId)
            return
        } else {
            profile = PlaceholderData.mainProfile
            isUsingPlaceholder = true
            collectionView.reloadData()
            return
        }

        guard SessionCredentials.current?.isValid == true else {
            profile = PlaceholderData.mainProfile
            isUsingPlaceholder = true
            collectionView.reloadData()
            return
        }

        InstagramAPIClient.shared.fetchUserProfile(username: targetUsername) { [weak self] result in
            switch result {
            case .success(let response):
                if let user = response.data?.user {
                    self?.profile = ModelAdapter.userProfile(from: user)
                    self?.isUsingPlaceholder = false
                    self?.collectionView.reloadData()

                    // Update nav title
                    let titleLabel = EmbossedLabel()
                    titleLabel.text = user.username
                    titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
                    titleLabel.textColor = .white
                    titleLabel.embossStyle = .raised
                    titleLabel.sizeToFit()
                    self?.navigationItem.titleView = titleLabel

                    // Fetch user's photos
                    if let id = user.id, let pk = Int64(id) {
                        self?.fetchUserPhotos(userId: pk)
                    }
                }
            case .failure:
                if self?.profile == nil {
                    self?.profile = PlaceholderData.mainProfile
                }
                self?.isUsingPlaceholder = true
                self?.collectionView.reloadData()
            }
        }
    }

    private func fetchOwnProfile(userId: String) {
        // For own profile, try web_profile_info won't work with user ID, so just show placeholder profile
        // and load the feed
        if let dsUserId = Int64(userId) {
            fetchUserPhotos(userId: dsUserId)
        }
        collectionView.reloadData()
    }

    private func fetchUserPhotos(userId: Int64) {
        InstagramAPIClient.shared.fetchUserFeed(userId: userId) { [weak self] result in
            switch result {
            case .success(let response):
                let photos = (response.items ?? []).filter { $0.mediaType == 1 }
                if !photos.isEmpty {
                    self?.userMediaItems = photos
                    self?.isUsingPlaceholder = false
                }
                self?.collectionView.reloadData()
            case .failure:
                break
            }
        }
    }
}

// MARK: - UICollectionView DataSource & Delegate

extension ProfileViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return isUsingPlaceholder ? placeholderColors.count : userMediaItems.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PhotoGridCell.identifier, for: indexPath) as? PhotoGridCell else {
            return UICollectionViewCell()
        }
        if isUsingPlaceholder {
            cell.configure(color: placeholderColors[indexPath.item])
        } else {
            cell.configure(with: userMediaItems[indexPath.item])
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let spacing: CGFloat = 2
        let totalSpacing = spacing * 2
        let width = (collectionView.bounds.width - totalSpacing) / 3
        return CGSize(width: floor(width), height: floor(width))
    }

    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let headerView = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: ProfileHeaderReusableView.identifier,
                for: indexPath
              ) as? ProfileHeaderReusableView else {
            return UICollectionReusableView()
        }
        headerView.configure(with: profile ?? PlaceholderData.mainProfile)
        return headerView
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        let width = collectionView.bounds.width
        let currentProfile = profile ?? PlaceholderData.mainProfile

        let bioText = currentProfile.bio as NSString
        let bioHeight = bioText.boundingRect(
            with: CGSize(width: width - 28, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin],
            attributes: [.font: UIFont.systemFont(ofSize: 14)],
            context: nil
        ).height

        let totalHeight: CGFloat = 14 + 72 + 10 + 30 + 10 + 18 + 2 + bioHeight + 2 + 18 + 10 + 44 + 4
        return CGSize(width: width, height: ceil(totalHeight))
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard !isUsingPlaceholder else { return }
        let media = userMediaItems[indexPath.item]
        let detailVC = PostDetailViewController(mediaItem: media)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - ProfileHeaderReusableView

class ProfileHeaderReusableView: UICollectionReusableView {

    static let identifier = "ProfileHeaderReusableView"

    private let profileHeader = ProfileHeaderView()
    private let viewToggleBar = ViewToggleBar()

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

        profileHeader.translatesAutoresizingMaskIntoConstraints = false
        addSubview(profileHeader)

        viewToggleBar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(viewToggleBar)

        NSLayoutConstraint.activate([
            profileHeader.topAnchor.constraint(equalTo: topAnchor),
            profileHeader.leadingAnchor.constraint(equalTo: leadingAnchor),
            profileHeader.trailingAnchor.constraint(equalTo: trailingAnchor),

            viewToggleBar.topAnchor.constraint(equalTo: profileHeader.bottomAnchor),
            viewToggleBar.leadingAnchor.constraint(equalTo: leadingAnchor),
            viewToggleBar.trailingAnchor.constraint(equalTo: trailingAnchor),
            viewToggleBar.heightAnchor.constraint(equalToConstant: 44),
            viewToggleBar.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    func configure(with profile: PlaceholderData.UserProfile) {
        profileHeader.configure(with: profile)
    }
}
