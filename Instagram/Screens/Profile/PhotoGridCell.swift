import UIKit

class PhotoGridCell: UICollectionViewCell {

    static let identifier = "PhotoGridCell"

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
        contentView.backgroundColor = .white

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
    }

    func configure(color: UIColor) {
        photoImageView.image = nil
        photoImageView.backgroundColor = color
    }

    func configure(with mediaItem: MediaItem) {
        photoImageView.backgroundColor = .lightGray
        let url = ModelAdapter.bestImageURL(from: mediaItem.imageVersions2?.candidates, targetWidth: 200)
        photoImageView.loadImage(from: url)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        photoImageView.cancelImageLoad()
        photoImageView.image = nil
        photoImageView.backgroundColor = .lightGray
    }
}
