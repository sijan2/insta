import UIKit

class PostDetailViewController: UIViewController {

    private let mediaItem: MediaItem
    private let tableView = UITableView()
    private var comments: [APIComment] = []
    private var isLoadingComments = false

    init(mediaItem: MediaItem) {
        self.mediaItem = mediaItem
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupTableView()
        view.backgroundColor = SkeuomorphicTheme.contentWhite
        loadComments()
    }

    private func setupNavigationBar() {
        let titleLabel = EmbossedLabel()
        titleLabel.text = "PHOTO"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textColor = .white
        titleLabel.embossStyle = .raised
        titleLabel.sizeToFit()
        navigationItem.titleView = titleLabel
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(CommentCell.self, forCellReuseIdentifier: CommentCell.identifier)
        tableView.separatorStyle = .singleLine
        tableView.separatorColor = UIColor(white: 0.88, alpha: 1.0)
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 50, bottom: 0, right: 0)
        tableView.backgroundColor = SkeuomorphicTheme.contentWhite
        tableView.showsVerticalScrollIndicator = false
        tableView.tableHeaderView = buildHeaderView()

        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    private func buildHeaderView() -> UIView {
        let screenWidth = UIScreen.main.bounds.width

        let header = UIView()

        // User info row
        let userRow = UIView()
        userRow.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(userRow)

        let avatar = UIImageView()
        avatar.translatesAutoresizingMaskIntoConstraints = false
        avatar.layer.cornerRadius = 4
        avatar.clipsToBounds = true
        avatar.layer.borderWidth = 1
        avatar.layer.borderColor = UIColor(white: 0.78, alpha: 1.0).cgColor
        avatar.backgroundColor = .lightGray
        avatar.contentMode = .scaleAspectFill
        avatar.loadImage(from: mediaItem.user?.profilePicUrl)
        userRow.addSubview(avatar)

        let usernameLabel = UILabel()
        usernameLabel.translatesAutoresizingMaskIntoConstraints = false
        usernameLabel.font = UIFont.boldSystemFont(ofSize: 13)
        usernameLabel.textColor = SkeuomorphicTheme.darkText
        usernameLabel.text = mediaItem.user?.username
        usernameLabel.isUserInteractionEnabled = true
        let usernameTap = UITapGestureRecognizer(target: self, action: #selector(headerUsernameTapped))
        usernameLabel.addGestureRecognizer(usernameTap)
        userRow.addSubview(usernameLabel)

        let locationLabel = UILabel()
        locationLabel.translatesAutoresizingMaskIntoConstraints = false
        locationLabel.font = UIFont.systemFont(ofSize: 11)
        locationLabel.textColor = SkeuomorphicTheme.linkBlue
        locationLabel.text = mediaItem.location?.name
        locationLabel.isHidden = mediaItem.location?.name == nil
        userRow.addSubview(locationLabel)

        // Photo
        let photoView = UIImageView()
        photoView.translatesAutoresizingMaskIntoConstraints = false
        photoView.contentMode = .scaleAspectFill
        photoView.clipsToBounds = true
        photoView.backgroundColor = .lightGray
        let photoURL = ModelAdapter.bestImageURL(from: mediaItem.imageVersions2?.candidates, targetWidth: Int(screenWidth))
        photoView.loadImage(from: photoURL)
        header.addSubview(photoView)

        // Likes
        let likesLabel = UILabel()
        likesLabel.translatesAutoresizingMaskIntoConstraints = false
        let likesString = NSMutableAttributedString()
        likesString.append(NSAttributedString(string: "\u{2665} ", attributes: [.font: UIFont.systemFont(ofSize: 13), .foregroundColor: SkeuomorphicTheme.darkText]))
        likesString.append(NSAttributedString(string: "\(PlaceholderData.formatCount(mediaItem.likeCount ?? 0)) likes", attributes: [.font: UIFont.boldSystemFont(ofSize: 13), .foregroundColor: SkeuomorphicTheme.darkText]))
        likesLabel.attributedText = likesString
        header.addSubview(likesLabel)

        // Caption
        let captionLabel = UILabel()
        captionLabel.translatesAutoresizingMaskIntoConstraints = false
        captionLabel.numberOfLines = 0
        if let captionText = mediaItem.caption?.text, !captionText.isEmpty {
            let attributed = NSMutableAttributedString(string: (mediaItem.user?.username ?? "") + " ", attributes: [.font: UIFont.boldSystemFont(ofSize: 13)])
            attributed.append(NSAttributedString(string: captionText, attributes: [.font: UIFont.systemFont(ofSize: 13)]))
            captionLabel.attributedText = attributed
        }
        header.addSubview(captionLabel)

        // Separator
        let separator = UIView()
        separator.translatesAutoresizingMaskIntoConstraints = false
        separator.backgroundColor = UIColor(white: 0.88, alpha: 1.0)
        header.addSubview(separator)

        NSLayoutConstraint.activate([
            userRow.topAnchor.constraint(equalTo: header.topAnchor),
            userRow.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            userRow.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            userRow.heightAnchor.constraint(equalToConstant: 48),

            avatar.leadingAnchor.constraint(equalTo: userRow.leadingAnchor, constant: 10),
            avatar.centerYAnchor.constraint(equalTo: userRow.centerYAnchor),
            avatar.widthAnchor.constraint(equalToConstant: 32),
            avatar.heightAnchor.constraint(equalToConstant: 32),

            usernameLabel.topAnchor.constraint(equalTo: avatar.topAnchor, constant: 1),
            usernameLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 8),

            locationLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 1),
            locationLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 8),

            photoView.topAnchor.constraint(equalTo: userRow.bottomAnchor),
            photoView.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            photoView.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            photoView.heightAnchor.constraint(equalToConstant: screenWidth),

            likesLabel.topAnchor.constraint(equalTo: photoView.bottomAnchor, constant: 8),
            likesLabel.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 10),
            likesLabel.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -10),

            captionLabel.topAnchor.constraint(equalTo: likesLabel.bottomAnchor, constant: 4),
            captionLabel.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 10),
            captionLabel.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -10),

            separator.topAnchor.constraint(equalTo: captionLabel.bottomAnchor, constant: 8),
            separator.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            separator.heightAnchor.constraint(equalToConstant: 0.5),
        ])

        // Calculate header size
        header.setNeedsLayout()
        header.layoutIfNeeded()
        let captionHeight = captionLabel.sizeThatFits(CGSize(width: screenWidth - 20, height: .greatestFiniteMagnitude)).height
        let totalHeight: CGFloat = 48 + screenWidth + 8 + 18 + 4 + captionHeight + 8 + 0.5
        header.frame = CGRect(x: 0, y: 0, width: screenWidth, height: totalHeight)

        return header
    }

    @objc private func headerUsernameTapped() {
        guard let username = mediaItem.user?.username else { return }
        let profileVC = ProfileViewController()
        profileVC.username = username
        navigationController?.pushViewController(profileVC, animated: true)
    }

    private func loadComments() {
        guard let mediaId = mediaItem.id ?? (mediaItem.pk.map { String($0) }) else { return }
        isLoadingComments = true

        InstagramAPIClient.shared.fetchComments(mediaId: mediaId) { [weak self] result in
            self?.isLoadingComments = false
            switch result {
            case .success(let response):
                self?.comments = response.comments ?? []
                self?.tableView.reloadData()
            case .failure:
                break
            }
        }
    }
}

// MARK: - UITableView

extension PostDetailViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return comments.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CommentCell.identifier, for: indexPath) as? CommentCell else {
            return UITableViewCell()
        }
        cell.configure(with: comments[indexPath.row])
        cell.onUsernameTap = { [weak self] username in
            let profileVC = ProfileViewController()
            profileVC.username = username
            self?.navigationController?.pushViewController(profileVC, animated: true)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
}

// MARK: - CommentCell

private class CommentCell: UITableViewCell {

    static let identifier = "CommentCell"

    private let avatarImageView = UIImageView()
    private let commentLabel = UILabel()
    private let timeLabel = UILabel()
    var onUsernameTap: ((String) -> Void)?
    private var username: String?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }

    private func setupCell() {
        selectionStyle = .none
        backgroundColor = SkeuomorphicTheme.contentWhite

        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        avatarImageView.layer.cornerRadius = 4
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.borderWidth = 0.5
        avatarImageView.layer.borderColor = UIColor(white: 0.78, alpha: 1.0).cgColor
        avatarImageView.backgroundColor = .lightGray
        avatarImageView.contentMode = .scaleAspectFill
        contentView.addSubview(avatarImageView)

        commentLabel.translatesAutoresizingMaskIntoConstraints = false
        commentLabel.numberOfLines = 0
        commentLabel.font = UIFont.systemFont(ofSize: 13)
        commentLabel.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(usernameTapped))
        commentLabel.addGestureRecognizer(tap)
        contentView.addSubview(commentLabel)

        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        timeLabel.font = UIFont.systemFont(ofSize: 11)
        timeLabel.textColor = SkeuomorphicTheme.grayText
        contentView.addSubview(timeLabel)

        NSLayoutConstraint.activate([
            avatarImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            avatarImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            avatarImageView.widthAnchor.constraint(equalToConstant: 30),
            avatarImageView.heightAnchor.constraint(equalToConstant: 30),

            commentLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            commentLabel.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 8),
            commentLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),

            timeLabel.topAnchor.constraint(equalTo: commentLabel.bottomAnchor, constant: 2),
            timeLabel.leadingAnchor.constraint(equalTo: commentLabel.leadingAnchor),
            timeLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
        ])
    }

    func configure(with comment: APIComment) {
        username = comment.user?.username
        avatarImageView.loadImage(from: comment.user?.profilePicUrl)

        let attributed = NSMutableAttributedString(
            string: (comment.user?.username ?? "") + " ",
            attributes: [.font: UIFont.boldSystemFont(ofSize: 13), .foregroundColor: SkeuomorphicTheme.darkText]
        )
        attributed.append(NSAttributedString(
            string: comment.text ?? "",
            attributes: [.font: UIFont.systemFont(ofSize: 13), .foregroundColor: SkeuomorphicTheme.darkText]
        ))
        commentLabel.attributedText = attributed

        timeLabel.text = ModelAdapter.timeAgo(from: comment.createdAt ?? 0)
    }

    @objc private func usernameTapped() {
        guard let username = username else { return }
        onUsernameTap?(username)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        avatarImageView.cancelImageLoad()
        avatarImageView.image = nil
        avatarImageView.backgroundColor = .lightGray
        commentLabel.attributedText = nil
        timeLabel.text = nil
        onUsernameTap = nil
    }
}
