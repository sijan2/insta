import UIKit

class SessionSettingsViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let cookieLabel = UILabel()
    private let cookieTextView = UITextView()
    private let claimLabel = UILabel()
    private let claimTextField = UITextField()
    private let saveButton = BeveledButton()
    private let statusLabel = UILabel()
    private let clearButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupUI()
        loadExistingCredentials()
    }

    private func setupNavigationBar() {
        let titleLabel = EmbossedLabel()
        titleLabel.text = "SETTINGS"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textColor = .white
        titleLabel.embossStyle = .raised
        titleLabel.sizeToFit()
        navigationItem.titleView = titleLabel
    }

    private func setupUI() {
        let texturedBg = TexturedView()
        texturedBg.baseColor = SkeuomorphicTheme.contentCream
        texturedBg.textureOpacity = 0.03
        texturedBg.frame = view.bounds
        texturedBg.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(texturedBg)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        // Cookie label
        cookieLabel.translatesAutoresizingMaskIntoConstraints = false
        cookieLabel.text = "Cookie Header"
        cookieLabel.font = UIFont.boldSystemFont(ofSize: 14)
        cookieLabel.textColor = SkeuomorphicTheme.darkText
        contentView.addSubview(cookieLabel)

        // Cookie text view
        cookieTextView.translatesAutoresizingMaskIntoConstraints = false
        cookieTextView.font = UIFont(name: "Menlo", size: 11) ?? UIFont.systemFont(ofSize: 11)
        cookieTextView.textColor = SkeuomorphicTheme.darkText
        cookieTextView.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        cookieTextView.layer.cornerRadius = SkeuomorphicTheme.mediumCornerRadius
        cookieTextView.layer.borderWidth = SkeuomorphicTheme.standardBorder
        cookieTextView.layer.borderColor = UIColor(white: 0.72, alpha: 1.0).cgColor
        cookieTextView.textContainerInset = UIEdgeInsets(top: 8, left: 6, bottom: 8, right: 6)
        cookieTextView.autocapitalizationType = .none
        cookieTextView.autocorrectionType = .no
        contentView.addSubview(cookieTextView)

        // Claim label
        claimLabel.translatesAutoresizingMaskIntoConstraints = false
        claimLabel.text = "x-ig-www-claim Header"
        claimLabel.font = UIFont.boldSystemFont(ofSize: 14)
        claimLabel.textColor = SkeuomorphicTheme.darkText
        contentView.addSubview(claimLabel)

        // Claim text field
        claimTextField.translatesAutoresizingMaskIntoConstraints = false
        claimTextField.font = UIFont(name: "Menlo", size: 12) ?? UIFont.systemFont(ofSize: 12)
        claimTextField.textColor = SkeuomorphicTheme.darkText
        claimTextField.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        claimTextField.layer.cornerRadius = SkeuomorphicTheme.mediumCornerRadius
        claimTextField.layer.borderWidth = SkeuomorphicTheme.standardBorder
        claimTextField.layer.borderColor = UIColor(white: 0.72, alpha: 1.0).cgColor
        claimTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 8, height: 0))
        claimTextField.leftViewMode = .always
        claimTextField.autocapitalizationType = .none
        claimTextField.autocorrectionType = .no
        contentView.addSubview(claimTextField)

        // Save button
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.setTitle("Save & Connect", for: .normal)
        saveButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 15)
        saveButton.gradientColors = [SkeuomorphicTheme.followButtonTop, SkeuomorphicTheme.followButtonBottom]
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = SkeuomorphicTheme.smallCornerRadius
        saveButton.layer.borderWidth = 1
        saveButton.layer.borderColor = UIColor(white: 0.0, alpha: 0.2).cgColor
        saveButton.addTarget(self, action: #selector(saveAndConnect), for: .touchUpInside)
        contentView.addSubview(saveButton)

        // Status label
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.font = UIFont.systemFont(ofSize: 13)
        statusLabel.textColor = SkeuomorphicTheme.grayText
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        contentView.addSubview(statusLabel)

        // Clear button
        clearButton.translatesAutoresizingMaskIntoConstraints = false
        clearButton.setTitle("Clear Session", for: .normal)
        clearButton.setTitleColor(.systemRed, for: .normal)
        clearButton.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        clearButton.addTarget(self, action: #selector(clearSession), for: .touchUpInside)
        contentView.addSubview(clearButton)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            cookieLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            cookieLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            cookieLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),

            cookieTextView.topAnchor.constraint(equalTo: cookieLabel.bottomAnchor, constant: 6),
            cookieTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            cookieTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
            cookieTextView.heightAnchor.constraint(equalToConstant: 120),

            claimLabel.topAnchor.constraint(equalTo: cookieTextView.bottomAnchor, constant: 16),
            claimLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            claimLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),

            claimTextField.topAnchor.constraint(equalTo: claimLabel.bottomAnchor, constant: 6),
            claimTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            claimTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
            claimTextField.heightAnchor.constraint(equalToConstant: 38),

            saveButton.topAnchor.constraint(equalTo: claimTextField.bottomAnchor, constant: 20),
            saveButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
            saveButton.heightAnchor.constraint(equalToConstant: 40),

            statusLabel.topAnchor.constraint(equalTo: saveButton.bottomAnchor, constant: 12),
            statusLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            statusLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),

            clearButton.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 20),
            clearButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            clearButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30),
        ])
    }

    private func loadExistingCredentials() {
        if let creds = SessionCredentials.current, creds.isValid {
            cookieTextView.text = creds.cookieHeaderValue()
            claimTextField.text = creds.igWwwClaim
            statusLabel.text = "Session active (user ID: \(creds.dsUserId))"
            statusLabel.textColor = UIColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0)
        }
    }

    @objc private func saveAndConnect() {
        guard let cookieString = cookieTextView.text, !cookieString.isEmpty else {
            showAlert(title: "Error", message: "Please paste your cookie header.")
            return
        }

        let claim = claimTextField.text ?? ""
        let credentials = SessionCredentials(fromRawCookieString: cookieString, igWwwClaim: claim)

        guard credentials.isValid else {
            showAlert(title: "Error", message: "Could not find sessionid, csrftoken, or ds_user_id in the cookie string.")
            return
        }

        // Save to keychain
        SessionCredentials.current = credentials

        // Test the connection
        statusLabel.text = "Verifying..."
        statusLabel.textColor = SkeuomorphicTheme.grayText
        saveButton.isEnabled = false

        InstagramAPIClient.shared.verifySession(userId: credentials.dsUserId) { [weak self] result in
            self?.saveButton.isEnabled = true
            switch result {
            case .success:
                self?.statusLabel.text = "Connected! (user ID: \(credentials.dsUserId))"
                self?.statusLabel.textColor = UIColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0)
                self?.showAlert(title: "Success", message: "Session verified. Your feed will now show real data.")
            case .failure(let error):
                self?.statusLabel.text = "Verification failed"
                self?.statusLabel.textColor = .systemRed
                self?.showAlert(title: "Verification Failed", message: error.localizedDescription)
            }
        }
    }

    @objc private func clearSession() {
        SessionCredentials.current = nil
        cookieTextView.text = ""
        claimTextField.text = ""
        statusLabel.text = "Session cleared. App will show placeholder data."
        statusLabel.textColor = SkeuomorphicTheme.grayText
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
