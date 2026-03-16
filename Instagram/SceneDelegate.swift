import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        let tabBarController = MainTabBarController()
        window.rootViewController = tabBarController
        window.makeKeyAndVisible()
        self.window = window

        if let shortcutItem = connectionOptions.shortcutItem {
            handleShortcut(shortcutItem)
        }
    }

    func windowScene(
        _ windowScene: UIWindowScene,
        performActionFor shortcutItem: UIApplicationShortcutItem,
        completionHandler: @escaping (Bool) -> Void
    ) {
        completionHandler(handleShortcut(shortcutItem))
    }

    @discardableResult
    private func handleShortcut(_ shortcutItem: UIApplicationShortcutItem) -> Bool {
        guard let tabBar = window?.rootViewController as? MainTabBarController else {
            return false
        }

        switch shortcutItem.type {
        case "com.experiment.instagram-classic.newpost":
            tabBar.selectedIndex = 2 // Camera
        case "com.experiment.instagram-classic.activity":
            tabBar.selectedIndex = 3 // Activity
        case "com.experiment.instagram-classic.search":
            tabBar.selectedIndex = 1 // Explore
        case "com.experiment.instagram-classic.direct":
            tabBar.selectedIndex = 0 // Home (direct messages would go here)
        default:
            return false
        }
        return true
    }

    func sceneDidDisconnect(_ scene: UIScene) {}
    func sceneDidBecomeActive(_ scene: UIScene) {}
    func sceneWillResignActive(_ scene: UIScene) {}
    func sceneWillEnterForeground(_ scene: UIScene) {}
    func sceneDidEnterBackground(_ scene: UIScene) {}
}
