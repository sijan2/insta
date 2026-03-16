import UIKit

class HomeFeedViewController: UIViewController {

    private let tableView = UITableView()
    private var posts: [PlaceholderData.FeedPost] = []
    private var nextMaxId: String?
    private var isLoadingMore = false
    private var mediaItems: [MediaItem] = []
    private let spinner = UIActivityIndicatorView(style: .medium)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupTableView()
        setupBackground()
        loadFeed()
    }

    private func setupNavigationBar() {
        let logoView = UIImageView(image: UIImage(named: "navigationBarLogo"))
        logoView.contentMode = .scaleAspectFit
        logoView.frame = CGRect(x: 0, y: 0, width: 123, height: 39)
        navigationItem.titleView = logoView

        let refreshButton = UIButton(type: .custom)
        refreshButton.setImage(UIImage(named: "navigationBarRefreshButton"), for: .normal)
        refreshButton.imageView?.contentMode = .scaleAspectFit
        refreshButton.frame = CGRect(x: 0, y: 0, width: 28, height: 28)
        refreshButton.addTarget(self, action: #selector(refreshTapped), for: .touchUpInside)
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: refreshButton)
    }

    @objc private func refreshTapped() {
        posts = []
        mediaItems = []
        nextMaxId = nil
        tableView.reloadData()
        loadFeed()
    }

    private func setupBackground() {
        let texturedBg = TexturedView()
        texturedBg.baseColor = SkeuomorphicTheme.contentCream
        texturedBg.textureOpacity = 0.03
        texturedBg.frame = view.bounds
        texturedBg.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        tableView.backgroundView = texturedBg
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.prefetchDataSource = self
        tableView.register(FeedPostCell.self, forCellReuseIdentifier: FeedPostCell.identifier)
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.showsVerticalScrollIndicator = false

        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        // Footer spinner for pagination
        spinner.frame = CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 44)
        tableView.tableFooterView = spinner
    }

    private func loadFeed() {
        guard let credentials = SessionCredentials.current, credentials.isValid else {
            posts = PlaceholderData.feedPosts.shuffled()
            tableView.reloadData()
            return
        }

        spinner.startAnimating()

        InstagramAPIClient.shared.fetchTimeline(maxId: nextMaxId) { [weak self] result in
            self?.spinner.stopAnimating()
            switch result {
            case .success(let response):
                let newItems = response.feedItems?.compactMap { $0.mediaOrAd } ?? []
                let newPosts = newItems.compactMap { ModelAdapter.feedPost(from: $0) }
                self?.mediaItems.append(contentsOf: newItems.filter { $0.mediaType == 1 })
                self?.posts.append(contentsOf: newPosts)
                self?.nextMaxId = response.nextMaxId
                self?.tableView.reloadData()
            case .failure:
                if self?.posts.isEmpty == true {
                    self?.posts = PlaceholderData.feedPosts.shuffled()
                    self?.tableView.reloadData()
                }
            }
        }
    }

    private func loadMore() {
        guard !isLoadingMore, nextMaxId != nil else { return }
        isLoadingMore = true
        loadFeed()
        isLoadingMore = false
    }

    private func mediaItem(for post: PlaceholderData.FeedPost) -> MediaItem? {
        guard let mediaId = post.mediaId else { return nil }
        return mediaItems.first { item in
            if let pk = item.pk { return String(pk) == mediaId || item.id == mediaId }
            return item.id == mediaId
        }
    }
}

extension HomeFeedViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return posts.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: FeedPostCell.identifier, for: indexPath) as? FeedPostCell else {
            return UITableViewCell()
        }
        cell.configure(with: posts[indexPath.row])
        cell.delegate = self
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 500
    }
}

extension HomeFeedViewController: UITableViewDataSourcePrefetching {
    func tableView(_ tableView: UITableView, prefetchRowsAt indexPaths: [IndexPath]) {
        let maxRow = posts.count - 1
        if indexPaths.contains(where: { $0.row >= maxRow - 2 }) {
            loadMore()
        }
    }
}

extension HomeFeedViewController: FeedPostCellDelegate {
    func feedPostCell(_ cell: FeedPostCell, didTapUsername username: String, userId: Int64?) {
        let profileVC = ProfileViewController()
        profileVC.username = username
        navigationController?.pushViewController(profileVC, animated: true)
    }

    func feedPostCell(_ cell: FeedPostCell, didTapPhoto post: PlaceholderData.FeedPost) {
        guard let media = mediaItem(for: post) else { return }
        let detailVC = PostDetailViewController(mediaItem: media)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}
