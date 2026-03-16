import UIKit

protocol FeedPostCellDelegate: AnyObject {
    func feedPostCell(_ cell: FeedPostCell, didTapUsername username: String, userId: Int64?)
    func feedPostCell(_ cell: FeedPostCell, didTapPhoto post: PlaceholderData.FeedPost)
}

class FeedPostCell: UITableViewCell {

    static let identifier = "FeedPostCell"

    weak var delegate: FeedPostCellDelegate?
    private var currentPost: PlaceholderData.FeedPost?

    // MARK: - UI Elements

    private let containerView = UIView()
    private let avatarImageView = UIImageView()
    private let usernameLabel = UILabel()
    private let locationLabel = UILabel()
    private let locationPin = UIImageView()
    private let timeIcon = UIImageView()
    private let timeLabel = UILabel()
    private let photoView = UIImageView()
    private let likeButton = UIButton(type: .system)
    private let commentButton = UIButton(type: .system)
    private let likesLabel = UILabel()
    private let captionLabel = UILabel()
    private let viewCommentsLabel = UILabel()
    private let topSeparator = UIView()
    private let bottomSeparator = UIView()
    private let headerBottomSeparator = UIView()
    private let footerTopSeparator = UIView()
    private let buttonBar = UIView()

    // MARK: - Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }

    // MARK: - Setup

    private func setupCell() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        setupContainer()
        setupHeader()
        setupPhoto()
        setupButtonBar()
        setupFooter()
        setupConstraints()
    }

    private func setupContainer() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = SkeuomorphicTheme.contentWhite
        contentView.addSubview(containerView)

        topSeparator.translatesAutoresizingMaskIntoConstraints = false
        topSeparator.backgroundColor = UIColor(white: 0.82, alpha: 1.0)
        containerView.addSubview(topSeparator)
    }

    private func setupHeader() {
        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        avatarImageView.layer.cornerRadius = 4
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.borderWidth = 1
        avatarImageView.layer.borderColor = UIColor(white: 0.78, alpha: 1.0).cgColor
        avatarImageView.contentMode = .scaleAspectFill
        containerView.addSubview(avatarImageView)

        usernameLabel.translatesAutoresizingMaskIntoConstraints = false
        usernameLabel.font = UIFont.boldSystemFont(ofSize: 13)
        usernameLabel.textColor = SkeuomorphicTheme.darkText
        usernameLabel.isUserInteractionEnabled = true
        let usernameTap = UITapGestureRecognizer(target: self, action: #selector(usernameTapped))
        usernameLabel.addGestureRecognizer(usernameTap)
        containerView.addSubview(usernameLabel)

        locationPin.translatesAutoresizingMaskIntoConstraints = false
        locationPin.image = UIImage(systemName: "mappin", withConfiguration: UIImage.SymbolConfiguration(pointSize: 9, weight: .medium))
        locationPin.tintColor = SkeuomorphicTheme.linkBlue
        locationPin.contentMode = .scaleAspectFit
        containerView.addSubview(locationPin)

        locationLabel.translatesAutoresizingMaskIntoConstraints = false
        locationLabel.font = UIFont.systemFont(ofSize: 11)
        locationLabel.textColor = SkeuomorphicTheme.linkBlue
        containerView.addSubview(locationLabel)

        timeIcon.translatesAutoresizingMaskIntoConstraints = false
        timeIcon.image = UIImage(systemName: "clock", withConfiguration: UIImage.SymbolConfiguration(pointSize: 10, weight: .regular))
        timeIcon.tintColor = SkeuomorphicTheme.grayText
        timeIcon.contentMode = .scaleAspectFit
        containerView.addSubview(timeIcon)

        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        timeLabel.font = UIFont.systemFont(ofSize: 11)
        timeLabel.textColor = SkeuomorphicTheme.grayText
        containerView.addSubview(timeLabel)

        headerBottomSeparator.translatesAutoresizingMaskIntoConstraints = false
        headerBottomSeparator.backgroundColor = UIColor(white: 0.88, alpha: 1.0)
        containerView.addSubview(headerBottomSeparator)
    }

    private func setupPhoto() {
        photoView.translatesAutoresizingMaskIntoConstraints = false
        photoView.backgroundColor = .lightGray
        photoView.contentMode = .scaleAspectFill
        photoView.clipsToBounds = true
        photoView.isUserInteractionEnabled = true
        let photoTap = UITapGestureRecognizer(target: self, action: #selector(photoTapped))
        photoView.addGestureRecognizer(photoTap)
        containerView.addSubview(photoView)
    }

    private func setupButtonBar() {
        buttonBar.translatesAutoresizingMaskIntoConstraints = false
        buttonBar.backgroundColor = SkeuomorphicTheme.contentWhite
        containerView.addSubview(buttonBar)

        let buttonConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)

        likeButton.translatesAutoresizingMaskIntoConstraints = false
        likeButton.setImage(UIImage(systemName: "heart", withConfiguration: buttonConfig), for: .normal)
        likeButton.tintColor = SkeuomorphicTheme.darkText
        buttonBar.addSubview(likeButton)

        commentButton.translatesAutoresizingMaskIntoConstraints = false
        commentButton.setImage(UIImage(systemName: "bubble.right", withConfiguration: buttonConfig), for: .normal)
        commentButton.tintColor = SkeuomorphicTheme.darkText
        buttonBar.addSubview(commentButton)

        footerTopSeparator.translatesAutoresizingMaskIntoConstraints = false
        footerTopSeparator.backgroundColor = UIColor(white: 0.88, alpha: 1.0)
        containerView.addSubview(footerTopSeparator)
    }

    private func setupFooter() {
        likesLabel.translatesAutoresizingMaskIntoConstraints = false
        likesLabel.font = UIFont.boldSystemFont(ofSize: 13)
        likesLabel.textColor = SkeuomorphicTheme.darkText
        containerView.addSubview(likesLabel)

        captionLabel.translatesAutoresizingMaskIntoConstraints = false
        captionLabel.font = UIFont.systemFont(ofSize: 13)
        captionLabel.textColor = SkeuomorphicTheme.darkText
        captionLabel.numberOfLines = 0
        containerView.addSubview(captionLabel)

        viewCommentsLabel.translatesAutoresizingMaskIntoConstraints = false
        viewCommentsLabel.font = UIFont.systemFont(ofSize: 12)
        viewCommentsLabel.textColor = SkeuomorphicTheme.grayText
        containerView.addSubview(viewCommentsLabel)

        bottomSeparator.translatesAutoresizingMaskIntoConstraints = false
        bottomSeparator.backgroundColor = UIColor(white: 0.82, alpha: 1.0)
        containerView.addSubview(bottomSeparator)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            topSeparator.topAnchor.constraint(equalTo: containerView.topAnchor),
            topSeparator.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            topSeparator.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            topSeparator.heightAnchor.constraint(equalToConstant: 0.5),

            avatarImageView.topAnchor.constraint(equalTo: topSeparator.bottomAnchor, constant: 8),
            avatarImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            avatarImageView.widthAnchor.constraint(equalToConstant: 32),
            avatarImageView.heightAnchor.constraint(equalToConstant: 32),

            usernameLabel.topAnchor.constraint(equalTo: avatarImageView.topAnchor, constant: 1),
            usernameLabel.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 8),

            locationPin.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 1),
            locationPin.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 8),
            locationPin.widthAnchor.constraint(equalToConstant: 10),
            locationPin.heightAnchor.constraint(equalToConstant: 12),

            locationLabel.centerYAnchor.constraint(equalTo: locationPin.centerYAnchor),
            locationLabel.leadingAnchor.constraint(equalTo: locationPin.trailingAnchor, constant: 2),

            timeLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),
            timeLabel.topAnchor.constraint(equalTo: avatarImageView.topAnchor, constant: 2),

            timeIcon.trailingAnchor.constraint(equalTo: timeLabel.leadingAnchor, constant: -3),
            timeIcon.centerYAnchor.constraint(equalTo: timeLabel.centerYAnchor),
            timeIcon.widthAnchor.constraint(equalToConstant: 12),
            timeIcon.heightAnchor.constraint(equalToConstant: 12),

            headerBottomSeparator.topAnchor.constraint(equalTo: avatarImageView.bottomAnchor, constant: 8),
            headerBottomSeparator.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            headerBottomSeparator.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            headerBottomSeparator.heightAnchor.constraint(equalToConstant: 0.5),

            photoView.topAnchor.constraint(equalTo: headerBottomSeparator.bottomAnchor),
            photoView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            photoView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            photoView.heightAnchor.constraint(equalTo: photoView.widthAnchor),

            buttonBar.topAnchor.constraint(equalTo: photoView.bottomAnchor),
            buttonBar.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            buttonBar.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            buttonBar.heightAnchor.constraint(equalToConstant: 40),

            likeButton.leadingAnchor.constraint(equalTo: buttonBar.leadingAnchor, constant: 8),
            likeButton.centerYAnchor.constraint(equalTo: buttonBar.centerYAnchor),
            likeButton.widthAnchor.constraint(equalToConstant: 34),
            likeButton.heightAnchor.constraint(equalToConstant: 34),

            commentButton.leadingAnchor.constraint(equalTo: likeButton.trailingAnchor, constant: 8),
            commentButton.centerYAnchor.constraint(equalTo: buttonBar.centerYAnchor),
            commentButton.widthAnchor.constraint(equalToConstant: 34),
            commentButton.heightAnchor.constraint(equalToConstant: 34),

            footerTopSeparator.topAnchor.constraint(equalTo: buttonBar.bottomAnchor),
            footerTopSeparator.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            footerTopSeparator.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            footerTopSeparator.heightAnchor.constraint(equalToConstant: 0.5),

            likesLabel.topAnchor.constraint(equalTo: footerTopSeparator.bottomAnchor, constant: 6),
            likesLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            likesLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),

            captionLabel.topAnchor.constraint(equalTo: likesLabel.bottomAnchor, constant: 4),
            captionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            captionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),

            viewCommentsLabel.topAnchor.constraint(equalTo: captionLabel.bottomAnchor, constant: 3),
            viewCommentsLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            viewCommentsLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),

            bottomSeparator.topAnchor.constraint(equalTo: viewCommentsLabel.bottomAnchor, constant: 8),
            bottomSeparator.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            bottomSeparator.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            bottomSeparator.heightAnchor.constraint(equalToConstant: 0.5),
            bottomSeparator.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
        ])
    }

    // MARK: - Actions

    @objc private func usernameTapped() {
        guard let post = currentPost else { return }
        delegate?.feedPostCell(self, didTapUsername: post.username, userId: post.userId)
    }

    @objc private func photoTapped() {
        guard let post = currentPost else { return }
        delegate?.feedPostCell(self, didTapPhoto: post)
    }

    // MARK: - Configure

    func configure(with post: PlaceholderData.FeedPost) {
        currentPost = post

        // Avatar: load from URL or fallback to color
        if let avatarURL = post.avatarURL {
            avatarImageView.loadImage(from: avatarURL)
        } else {
            avatarImageView.image = nil
            avatarImageView.backgroundColor = post.avatarColor
        }

        usernameLabel.text = post.username
        timeLabel.text = post.timeAgo

        // Photo: load from URL or fallback to color
        if let photoURL = post.photoURL {
            photoView.loadImage(from: photoURL)
        } else {
            photoView.image = nil
            photoView.backgroundColor = post.photoColor
        }

        // Location
        if let location = post.location {
            locationLabel.text = location
            locationLabel.isHidden = false
            locationPin.isHidden = false
        } else {
            locationLabel.isHidden = true
            locationPin.isHidden = true
        }

        // Likes with heart bullet
        let likesString = NSMutableAttributedString()
        likesString.append(NSAttributedString(
            string: "\u{2665} ",
            attributes: [.font: UIFont.systemFont(ofSize: 13), .foregroundColor: SkeuomorphicTheme.darkText]
        ))
        likesString.append(NSAttributedString(
            string: "\(PlaceholderData.formatCount(post.likesCount)) likes",
            attributes: [.font: UIFont.boldSystemFont(ofSize: 13), .foregroundColor: SkeuomorphicTheme.darkText]
        ))
        likesLabel.attributedText = likesString

        let attributed = NSMutableAttributedString(
            string: post.username + " ",
            attributes: [.font: UIFont.boldSystemFont(ofSize: 13)]
        )
        attributed.append(NSAttributedString(
            string: post.caption,
            attributes: [.font: UIFont.systemFont(ofSize: 13)]
        ))
        captionLabel.attributedText = attributed

        if post.commentsCount > 0 {
            viewCommentsLabel.text = "View all \(post.commentsCount) comments"
        } else {
            viewCommentsLabel.text = nil
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        avatarImageView.cancelImageLoad()
        avatarImageView.image = nil
        avatarImageView.backgroundColor = .lightGray
        photoView.cancelImageLoad()
        photoView.image = nil
        photoView.backgroundColor = .lightGray
        usernameLabel.text = nil
        timeLabel.text = nil
        likesLabel.attributedText = nil
        captionLabel.text = nil
        viewCommentsLabel.text = nil
        locationLabel.text = nil
        locationLabel.isHidden = true
        locationPin.isHidden = true
        currentPost = nil
    }
}
