import UIKit

protocol FilterPickerViewDelegate: AnyObject {
    func filterPickerView(_ picker: FilterPickerView, didSelectFilter filter: InstagramFilterType)
}

final class FilterPickerView: UIView {

    weak var delegate: FilterPickerViewDelegate?

    private let backgroundImageView = UIImageView()
    private var collectionView: UICollectionView!
    private let filters = InstagramFilterType.allCases
    private var thumbnails: [InstagramFilterType: UIImage] = [:]
    private var selectedFilter: InstagramFilterType = .normal
    private var currentGenerationID: UUID?

    private let cellSize = CGSize(width: 74, height: 88)
    private static let cellIdentifier = "FilterCell"

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.contentMode = .scaleToFill
        backgroundImageView.image = UIImage(named: "filterChooserBackground")?.resizableImage(
            withCapInsets: UIEdgeInsets(top: 24, left: 24, bottom: 24, right: 24),
            resizingMode: .stretch
        )
        addSubview(backgroundImageView)

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = cellSize
        layout.minimumInteritemSpacing = 4
        layout.minimumLineSpacing = 6
        layout.sectionInset = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(FilterThumbnailCell.self, forCellWithReuseIdentifier: FilterPickerView.cellIdentifier)
        addSubview(collectionView)

        thumbnails = defaultThumbnails()

        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: bottomAnchor),

            collectionView.topAnchor.constraint(equalTo: topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    func setSourceImage(_ image: UIImage) {
        let generationID = UUID()
        currentGenerationID = generationID

        thumbnails = defaultThumbnails()
        collectionView.reloadData()

        FilterThumbnailGenerator.shared.clearCache()
        FilterThumbnailGenerator.shared.generateAllThumbnails(
            from: image,
            progress: { [weak self] filterType, thumbnail in
                guard let self = self, self.currentGenerationID == generationID else { return }
                self.thumbnails[filterType] = thumbnail
                if let index = self.filters.firstIndex(of: filterType) {
                    self.collectionView.reloadItems(at: [IndexPath(item: index, section: 0)])
                }
            },
            completion: { [weak self] in
                guard let self = self, self.currentGenerationID == generationID else { return }
                self.collectionView.reloadData()
            }
        )
    }

    func selectFilter(_ filter: InstagramFilterType) {
        selectedFilter = filter
        collectionView.reloadData()

        if let index = filters.firstIndex(of: filter) {
            collectionView.scrollToItem(
                at: IndexPath(item: index, section: 0),
                at: .centeredHorizontally,
                animated: true
            )
        }
    }

    var currentFilter: InstagramFilterType {
        selectedFilter
    }

    private func defaultThumbnails() -> [InstagramFilterType: UIImage] {
        Dictionary(
            uniqueKeysWithValues: filters.compactMap { filter in
                guard let asset = UIImage(named: filter.tileAssetName) else { return nil }
                return (filter, asset)
            }
        )
    }
}

extension FilterPickerView: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        filters.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: FilterPickerView.cellIdentifier,
            for: indexPath
        ) as! FilterThumbnailCell
        let filter = filters[indexPath.item]
        cell.configure(
            filterName: filter.displayName,
            thumbnail: thumbnails[filter],
            isSelected: filter == selectedFilter
        )
        return cell
    }
}

extension FilterPickerView: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let filter = filters[indexPath.item]
        guard filter != selectedFilter else { return }
        selectedFilter = filter
        collectionView.reloadData()
        delegate?.filterPickerView(self, didSelectFilter: filter)
    }
}

private final class FilterThumbnailCell: UICollectionViewCell {

    private let frameImageView = UIImageView()
    private let thumbnailImageView = UIImageView()
    private let selectionMarkerView = UIImageView()
    private let nameLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }

    private func setupCell() {
        contentView.backgroundColor = .clear

        frameImageView.translatesAutoresizingMaskIntoConstraints = false
        frameImageView.contentMode = .scaleToFill
        contentView.addSubview(frameImageView)

        thumbnailImageView.translatesAutoresizingMaskIntoConstraints = false
        thumbnailImageView.contentMode = .scaleAspectFill
        thumbnailImageView.clipsToBounds = true
        thumbnailImageView.layer.cornerRadius = 2
        thumbnailImageView.backgroundColor = UIColor(white: 0.10, alpha: 1.0)
        contentView.addSubview(thumbnailImageView)

        selectionMarkerView.translatesAutoresizingMaskIntoConstraints = false
        selectionMarkerView.contentMode = .scaleAspectFit
        selectionMarkerView.image = UIImage(named: "glCameraSelectedFilter")
        contentView.addSubview(selectionMarkerView)

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = UIFont.systemFont(ofSize: 10, weight: .semibold)
        nameLabel.textAlignment = .center
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.6
        contentView.addSubview(nameLabel)

        NSLayoutConstraint.activate([
            frameImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            frameImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            frameImageView.widthAnchor.constraint(equalToConstant: 70),
            frameImageView.heightAnchor.constraint(equalToConstant: 65),

            thumbnailImageView.topAnchor.constraint(equalTo: frameImageView.topAnchor, constant: 4),
            thumbnailImageView.centerXAnchor.constraint(equalTo: frameImageView.centerXAnchor),
            thumbnailImageView.widthAnchor.constraint(equalToConstant: 57),
            thumbnailImageView.heightAnchor.constraint(equalToConstant: 57),

            selectionMarkerView.topAnchor.constraint(equalTo: frameImageView.bottomAnchor, constant: -1),
            selectionMarkerView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            selectionMarkerView.widthAnchor.constraint(equalToConstant: 21),
            selectionMarkerView.heightAnchor.constraint(equalToConstant: 11),

            nameLabel.topAnchor.constraint(equalTo: selectionMarkerView.bottomAnchor, constant: 2),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 2),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -2),
        ])
    }

    func configure(filterName: String, thumbnail: UIImage?, isSelected: Bool) {
        frameImageView.image = UIImage(
            named: isSelected ? "filterChooserItemSelected" : "filterChoserItemUnselected"
        )
        thumbnailImageView.image = thumbnail
        selectionMarkerView.isHidden = !isSelected
        nameLabel.text = filterName
        nameLabel.textColor = isSelected ? .white : UIColor(white: 0.82, alpha: 1.0)
    }
}
