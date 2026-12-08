//
//  SceneDelegate.swift
//  Magneto
//
//  Created by syan on 23/09/2020.
//

import UIKit

class SceneDelegate: NSObject, UIWindowSceneDelegate {
    private var scenes: [UIWindowScene] = []
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        if let scene = scene as? UIWindowScene {
            self.scenes.append(scene)
        }
    }
    
    func sceneDidDisconnect(_ scene: UIScene) {
        self.scenes.removeAll(where: { $0 == (scene as? UIWindowScene) })
    }
}


/*
class SceneDelegate: NSObject, UIWindowSceneDelegate {
    private var window: SYWindow?

    lazy var mainVC = MainVC()
    private lazy var navigationController = NavigationController(rootViewController: mainVC)

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        window = SYWindow.mainWindow(windowScene: windowScene, rootViewController: navigationController)
        #if DEBUG
        window?.enableSlowAnimationsOnShake = true
        #endif

        #if targetEnvironment(macCatalyst)
        if let titlebar = windowScene.titlebar {
            titlebar.titleVisibility = .hidden
            titlebar.toolbar = nil
        }
        #endif

        DispatchQueue.main.async {
            // surprisingly not done automatically ¯\_(ツ)_/¯
            self.scene(scene, openURLContexts: connectionOptions.urlContexts)

            // check updates
            ViewRouter.shared.handleUpdateCheck(in: windowScene)
        }
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let magnetURL = URLContexts.map(\.url).first(where: { $0.scheme == "magnet" }) else { return }
        mainVC.loadViewIfNeeded()
        mainVC.openTorrentPopup(with: .resolved(.url(magnetURL)), sender: nil)
    }
}
*/
