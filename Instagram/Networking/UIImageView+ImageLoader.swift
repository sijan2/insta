import UIKit

private var imageLoadTaskKey: UInt8 = 0

extension UIImageView {

    private var currentLoadTaskId: UUID? {
        get { objc_getAssociatedObject(self, &imageLoadTaskKey) as? UUID }
        set { objc_setAssociatedObject(self, &imageLoadTaskKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    func loadImage(from urlString: String?, placeholder: UIImage? = nil) {
        // Cancel any previous load
        cancelImageLoad()

        image = placeholder

        guard let urlString = urlString, !urlString.isEmpty else { return }

        let taskId = ImageLoader.shared.loadImage(from: urlString) { [weak self] completedTaskId, loadedImage in
            guard let self = self else { return }
            guard self.currentLoadTaskId == completedTaskId else { return }
            if let loadedImage = loadedImage {
                UIView.transition(with: self, duration: 0.2, options: .transitionCrossDissolve, animations: {
                    self.image = loadedImage
                    self.backgroundColor = nil
                })
            }
            self.currentLoadTaskId = nil
        }
        currentLoadTaskId = taskId
    }

    func cancelImageLoad() {
        if let taskId = currentLoadTaskId {
            ImageLoader.shared.cancelLoad(taskId)
            currentLoadTaskId = nil
        }
    }
}
