import UIKit

class ProfileHeaderView: UIView {

    // MARK: - UI Elements

    private let avatarContainer = UIView()
    private let avatarImageView = UIImageView()
    private let statsContainer = UIView()
    private let postsStatView = StatView()
    private let followersStatView = StatView()
    private let followingStatView = StatView()
    private let followButton = BeveledButton()
    private let nameLabel = UILabel()
    private let bioLabel = UILabel()
    private let websiteLabel = UILabel()

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    // MARK: - Setup

    private func setupUI() {
        backgroundColor = SkeuomorphicTheme.contentWhite

        setupAvatar()
        setupStats()
        setupFollowButton()
        setupBio()
        setupConstraints()
    }

    private func setupAvatar() {
        avatarContainer.translatesAutoresizingMaskIntoConstraints = false
        avatarContainer.layer.shadowColor = UIColor.black.cgColor
        avatarContainer.layer.shadowOpacity = 0.15
        avatarContainer.layer.shadowOffset = CGSize(width: 0, height: 1)
        avatarContainer.layer.shadowRadius = 3.0
        addSubview(avatarContainer)

        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        avatarImageView.layer.cornerRadius = SkeuomorphicTheme.avatarCornerRadius
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.borderWidth = 1.0
        avatarImageView.layer.borderColor = UIColor(white: 0.78, alpha: 1.0).cgColor
        avatarImageView.backgroundColor = PlaceholderData.mainProfile.avatarColor
        avatarImageView.contentMode = .scaleAspectFill
        avatarContainer.addSubview(avatarImageView)
    }

    private func setupStats() {
        statsContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(statsContainer)

        postsStatView.translatesAutoresizingMaskIntoConstraints = false
        followersStatView.translatesAutoresizingMaskIntoConstraints = false
        followingStatView.translatesAutoresizingMaskIntoConstraints = false

        statsContainer.addSubview(postsStatView)
        statsContainer.addSubview(followersStatView)
        statsContainer.addSubview(followingStatView)

        NSLayoutConstraint.activate([
            postsStatView.topAnchor.constraint(equalTo: statsContainer.topAnchor),
            postsStatView.bottomAnchor.constraint(equalTo: statsContainer.bottomAnchor),
            postsStatView.leadingAnchor.constraint(equalTo: statsContainer.leadingAnchor),

            followersStatView.topAnchor.constraint(equalTo: statsContainer.topAnchor),
            followersStatView.bottomAnchor.constraint(equalTo: statsContainer.bottomAnchor),
            followersStatView.leadingAnchor.constraint(equalTo: postsStatView.trailingAnchor, constant: 4),

            followingStatView.topAnchor.constraint(equalTo: statsContainer.topAnchor),
            followingStatView.bottomAnchor.constraint(equalTo: statsContainer.bottomAnchor),
            followingStatView.leadingAnchor.constraint(equalTo: followersStatView.trailingAnchor, constant: 4),
            followingStatView.trailingAnchor.constraint(lessThanOrEqualTo: statsContainer.trailingAnchor),

            postsStatView.widthAnchor.constraint(equalTo: followersStatView.widthAnchor),
            followersStatView.widthAnchor.constraint(equalTo: followingStatView.widthAnchor),
        ])
    }

    private func setupFollowButton() {
        followButton.translatesAutoresizingMaskIntoConstraints = false
        followButton.setTitle("Follow", for: .normal)
        followButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        followButton.gradientColors = [
            SkeuomorphicTheme.followButtonTop,
            SkeuomorphicTheme.followButtonBottom
        ]
        followButton.setTitleColor(.white, for: .normal)
        followButton.layer.cornerRadius = SkeuomorphicTheme.smallCornerRadius
        followButton.layer.borderWidth = 1
        followButton.layer.borderColor = UIColor(white: 0.0, alpha: 0.2).cgColor
        addSubview(followButton)
    }

    private func setupBio() {
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = UIFont.boldSystemFont(ofSize: 14)
        nameLabel.textColor = SkeuomorphicTheme.darkText
        addSubview(nameLabel)

        bioLabel.translatesAutoresizingMaskIntoConstraints = false
        bioLabel.font = UIFont.systemFont(ofSize: 14)
        bioLabel.textColor = SkeuomorphicTheme.darkText
        bioLabel.numberOfLines = 0
        addSubview(bioLabel)

        websiteLabel.translatesAutoresizingMaskIntoConstraints = false
        websiteLabel.font = UIFont.systemFont(ofSize: 14)
        websiteLabel.textColor = SkeuomorphicTheme.linkBlue
        addSubview(websiteLabel)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            avatarContainer.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            avatarContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            avatarContainer.widthAnchor.constraint(equalToConstant: 72),
            avatarContainer.heightAnchor.constraint(equalToConstant: 72),

            avatarImageView.topAnchor.constraint(equalTo: avatarContainer.topAnchor),
            avatarImageView.leadingAnchor.constraint(equalTo: avatarContainer.leadingAnchor),
            avatarImageView.trailingAnchor.constraint(equalTo: avatarContainer.trailingAnchor),
            avatarImageView.bottomAnchor.constraint(equalTo: avatarContainer.bottomAnchor),

            statsContainer.centerYAnchor.constraint(equalTo: avatarContainer.centerYAnchor, constant: -4),
            statsContainer.leadingAnchor.constraint(equalTo: avatarContainer.trailingAnchor, constant: 16),
            statsContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            statsContainer.heightAnchor.constraint(equalToConstant: 40),

            followButton.topAnchor.constraint(equalTo: avatarContainer.bottomAnchor, constant: 10),
            followButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            followButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            followButton.heightAnchor.constraint(equalToConstant: 30),

            nameLabel.topAnchor.constraint(equalTo: followButton.bottomAnchor, constant: 10),
            nameLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            nameLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),

            bioLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),
            bioLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            bioLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),

            websiteLabel.topAnchor.constraint(equalTo: bioLabel.bottomAnchor, constant: 2),
            websiteLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            websiteLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            websiteLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10),
        ])
    }

    func configure(with profile: PlaceholderData.UserProfile) {
        // Avatar: load from URL or fallback to color
        if let avatarURL = profile.avatarURL {
            avatarImageView.loadImage(from: avatarURL)
        } else {
            avatarImageView.image = nil
            avatarImageView.backgroundColor = profile.avatarColor
        }

        nameLabel.text = profile.displayName
        bioLabel.text = profile.bio
        websiteLabel.text = profile.website
        postsStatView.configure(count: profile.postsCount, label: "photos")
        followersStatView.configure(count: profile.followersCount, label: "followers")
        followingStatView.configure(count: profile.followingCount, label: "following")
    }
}

// MARK: - StatView

private class StatView: UIView {

    private let countLabel = UILabel()
    private let titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 1
        addSubview(stack)

        countLabel.font = UIFont.boldSystemFont(ofSize: 16)
        countLabel.textColor = SkeuomorphicTheme.darkText
        countLabel.textAlignment = .center
        stack.addArrangedSubview(countLabel)

        titleLabel.font = UIFont.systemFont(ofSize: 11)
        titleLabel.textColor = SkeuomorphicTheme.grayText
        titleLabel.textAlignment = .center
        stack.addArrangedSubview(titleLabel)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])
    }

    func configure(count: Int, label: String) {
        countLabel.text = PlaceholderData.formatCount(count)
        titleLabel.text = label
    }
}
