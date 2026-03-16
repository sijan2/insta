import UIKit

class MainTabBarController: UITabBarController {

    private var customTabBarRef: CustomTabBar?

    override func viewDidLoad() {
        super.viewDidLoad()

        let customTabBar = CustomTabBar()
        self.customTabBarRef = customTabBar
        setValue(customTabBar, forKey: "tabBar")

        let homeVC = HomeFeedViewController()
        let homeNav = createNavController(root: homeVC, tag: 0)

        let exploreVC = ExploreViewController()
        let exploreNav = createNavController(root: exploreVC, tag: 1)

        let cameraVC = CameraViewController()
        let cameraNav = createNavController(root: cameraVC, tag: 2)

        let activityVC = ActivityViewController()
        let activityNav = createNavController(root: activityVC, tag: 3)

        let profileVC = ProfileViewController()
        let profileNav = createNavController(root: profileVC, tag: 4)

        viewControllers = [homeNav, exploreNav, cameraNav, activityNav, profileNav]

        // Set up tab bar items with tiny transparent images so UIKit creates the tab bar buttons
        let tinyImage = UIImage()
        for (index, vc) in (viewControllers ?? []).enumerated() {
            vc.tabBarItem = UITabBarItem(title: nil, image: tinyImage, tag: index)
            vc.tabBarItem.imageInsets = UIEdgeInsets(top: 6, left: 0, bottom: -6, right: 0)
        }

        customTabBar.onTabSelected = { [weak self] index in
            self?.selectedIndex = index
        }

        customTabBar.setSelectedIndex(0)
        delegate = self
    }

    override var selectedIndex: Int {
        didSet {
            customTabBarRef?.setSelectedIndex(selectedIndex)
        }
    }

    private func createNavController(root: UIViewController, tag: Int) -> UINavigationController {
        let navController = UINavigationController(rootViewController: root)
        NavigationBarAppearance.apply(to: navController.navigationBar)
        return navController
    }
}

extension MainTabBarController: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        if let index = viewControllers?.firstIndex(of: viewController) {
            customTabBarRef?.setSelectedIndex(index)
        }
    }
}
