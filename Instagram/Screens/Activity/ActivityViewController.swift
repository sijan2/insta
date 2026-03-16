import UIKit

class ActivityViewController: UIViewController {

    private let segmentedControl = UISegmentedControl(items: ["Following", "You"])
    private let segmentedContainer = UIView()
    private let tableView = UITableView()
    private let activities = PlaceholderData.activityItems

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupSegmentedControl()
        setupTableView()
        setupBackground()
    }

    private func setupNavigationBar() {
        // 2012 Instagram: "News" was the title for activity tab
        let titleLabel = EmbossedLabel()
        titleLabel.text = "News"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = .white
        titleLabel.embossStyle = .raised
        titleLabel.sizeToFit()
        navigationItem.titleView = titleLabel
    }

    private func setupBackground() {
        let texturedBg = TexturedView()
        texturedBg.baseColor = SkeuomorphicTheme.contentCream
        texturedBg.textureOpacity = 0.03
        texturedBg.frame = view.bounds
        texturedBg.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.insertSubview(texturedBg, at: 0)
    }

    private func setupSegmentedControl() {
        segmentedContainer.translatesAutoresizingMaskIntoConstraints = false
        segmentedContainer.backgroundColor = SkeuomorphicTheme.contentWhite
        segmentedContainer.layer.borderWidth = SkeuomorphicTheme.thinBorder
        segmentedContainer.layer.borderColor = SkeuomorphicTheme.lightGrayBorder.cgColor
        segmentedContainer.layer.shadowColor = UIColor.black.cgColor
        segmentedContainer.layer.shadowOpacity = 0.08
        segmentedContainer.layer.shadowOffset = CGSize(width: 0, height: 1)
        segmentedContainer.layer.shadowRadius = 1.0
        view.addSubview(segmentedContainer)

        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        segmentedControl.selectedSegmentIndex = 1

        let normalAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: SkeuomorphicTheme.darkText,
            .font: UIFont.boldSystemFont(ofSize: 13)
        ]
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 13)
        ]
        segmentedControl.setTitleTextAttributes(normalAttributes, for: .normal)
        segmentedControl.setTitleTextAttributes(selectedAttributes, for: .selected)
        segmentedControl.selectedSegmentTintColor = SkeuomorphicTheme.navBarMidBlue
        segmentedControl.backgroundColor = UIColor(white: 0.90, alpha: 1.0)
        segmentedControl.layer.borderWidth = 1
        segmentedControl.layer.borderColor = UIColor(white: 0.75, alpha: 1.0).cgColor
        segmentedControl.layer.cornerRadius = SkeuomorphicTheme.smallCornerRadius

        segmentedContainer.addSubview(segmentedControl)

        NSLayoutConstraint.activate([
            segmentedContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            segmentedContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            segmentedContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            segmentedContainer.heightAnchor.constraint(equalToConstant: 50),

            segmentedControl.centerYAnchor.constraint(equalTo: segmentedContainer.centerYAnchor),
            segmentedControl.leadingAnchor.constraint(equalTo: segmentedContainer.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: segmentedContainer.trailingAnchor, constant: -16),
            segmentedControl.heightAnchor.constraint(equalToConstant: 32),
        ])
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ActivityCell.self, forCellReuseIdentifier: ActivityCell.identifier)
        tableView.separatorStyle = .singleLine
        tableView.separatorColor = UIColor(white: 0.85, alpha: 1.0)
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 60, bottom: 0, right: 0)
        tableView.backgroundColor = .clear
        tableView.showsVerticalScrollIndicator = false

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: segmentedContainer.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }
}

extension ActivityViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return activities.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ActivityCell.identifier, for: indexPath) as? ActivityCell else {
            return UITableViewCell()
        }
        cell.configure(with: activities[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 64
    }
}

// MARK: - ActivityCell

class ActivityCell: UITableViewCell {

    static let identifier = "ActivityCell"

    private let avatarView = UIView()
    private let textContentLabel = UILabel()
    private let timeLabel = UILabel()
    private let thumbnailView = UIView()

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

        // 2012 Instagram: rounded square avatars, not circular
        avatarView.translatesAutoresizingMaskIntoConstraints = false
        avatarView.layer.cornerRadius = 4
        avatarView.clipsToBounds = true
        avatarView.layer.borderWidth = 1
        avatarView.layer.borderColor = UIColor(white: 0.78, alpha: 1.0).cgColor
        contentView.addSubview(avatarView)

        textContentLabel.translatesAutoresizingMaskIntoConstraints = false
        textContentLabel.font = UIFont.systemFont(ofSize: 13)
        textContentLabel.textColor = SkeuomorphicTheme.darkText
        textContentLabel.numberOfLines = 2
        contentView.addSubview(textContentLabel)

        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        timeLabel.font = UIFont.systemFont(ofSize: 12)
        timeLabel.textColor = SkeuomorphicTheme.grayText
        contentView.addSubview(timeLabel)

        thumbnailView.translatesAutoresizingMaskIntoConstraints = false
        thumbnailView.layer.cornerRadius = 2
        thumbnailView.layer.borderWidth = 0.5
        thumbnailView.layer.borderColor = UIColor(white: 0.78, alpha: 1.0).cgColor
        contentView.addSubview(thumbnailView)

        NSLayoutConstraint.activate([
            avatarView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            avatarView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            avatarView.widthAnchor.constraint(equalToConstant: 38),
            avatarView.heightAnchor.constraint(equalToConstant: 38),

            thumbnailView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            thumbnailView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            thumbnailView.widthAnchor.constraint(equalToConstant: 44),
            thumbnailView.heightAnchor.constraint(equalToConstant: 44),

            textContentLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 10),
            textContentLabel.trailingAnchor.constraint(equalTo: thumbnailView.leadingAnchor, constant: -8),
            textContentLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),

            timeLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 10),
            timeLabel.topAnchor.constraint(equalTo: textContentLabel.bottomAnchor, constant: 2),
        ])
    }

    func configure(with item: PlaceholderData.ActivityItem) {
        avatarView.backgroundColor = item.avatarColor

        let attributed = NSMutableAttributedString(
            string: item.username + " ",
            attributes: [
                .font: UIFont.boldSystemFont(ofSize: 13),
                .foregroundColor: SkeuomorphicTheme.darkText
            ]
        )
        attributed.append(NSAttributedString(
            string: item.action,
            attributes: [
                .font: UIFont.systemFont(ofSize: 13),
                .foregroundColor: SkeuomorphicTheme.darkText
            ]
        ))
        textContentLabel.attributedText = attributed

        timeLabel.text = item.timeAgo

        if let color = item.thumbnailColor {
            thumbnailView.backgroundColor = color
            thumbnailView.isHidden = false
        } else {
            thumbnailView.isHidden = true
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        avatarView.backgroundColor = .lightGray
        textContentLabel.text = nil
        timeLabel.text = nil
        thumbnailView.backgroundColor = .clear
        thumbnailView.isHidden = true
    }
}
