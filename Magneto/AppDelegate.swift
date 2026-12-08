//
//  AppDelegate.swift
//  Magneto
//
//  Created by syan on 28/11/2018.
//

import Foundation
import UIKit
import Disco
import Network
import WebKit

// TODO: pull data from Hapier, if it errors with a 'server not found' then try locally (or the opposite?)
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        UINavigationBar.appearance().backIndicatorImage = UIImage(resource: .chevronLeft)
        UINavigationBar.appearance().backIndicatorTransitionMaskImage = UIImage(resource: .chevronLeft)
        
        HostnameResolver.shared.start()
        HostStatusManager.shared.start()
        self.updateObservedHosts()
        NotificationCenter.default.addObserver(forName: .clientsChanged, object: nil, queue: .main) { _ in
            self.updateObservedHosts()
        }
        NWConnection.askLocalNetworkAccess({ _ in () })
        
        #if DEBUG
        let dataStore = WKWebsiteDataStore.default()
        dataStore.fetchDataRecords(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes()) { records in
          dataStore.removeData(
            ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(),
            for: records,
            completionHandler: {}
          )
        }
        #endif

        return true
    }
    
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let sceneConfig = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        sceneConfig.delegateClass = SceneDelegate.self
        return sceneConfig
    }
    
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        switch UIDevice.current.userInterfaceIdiom {
        case .phone:
            return .allButUpsideDown
            
        default:
            return .all
        }
    }
}

extension AppDelegate {
    private func updateObservedHosts() {
        HostStatusManager.shared.hosts = Preferences.shared.clients.map { .init(host: $0.host, port: $0.portOrDefault) }
    }
}


/*
import UIKit
import SYKit
import Disco
import Network
import BrightFutures
import WebKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    static var obtain: AppDelegate {
        return UIApplication.shared.delegate as! AppDelegate
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        HostnameResolver.shared.start()

        HostStatusManager.shared.start()
        self.updateObservedHosts()
        NotificationCenter.default.addObserver(forName: .clientsChanged, object: nil, queue: .main) { _ in
            self.updateObservedHosts()
        }

        NWConnection.askLocalNetworkAccess({ _ in () })

        #if DEBUG
        let dataStore = WKWebsiteDataStore.default()
        dataStore.fetchDataRecords(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes()) { records in
          dataStore.removeData(
            ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(),
            for: records,
            completionHandler: {}
          )
        }
        #endif

        return true
    }

    private func updateObservedHosts() {
        HostStatusManager.shared.hosts = Preferences.shared.clients.map { .init(host: $0.host, port: $0.portOrDefault) }
    }

    func loadPageContentUsingWebKit(_ url: URL) -> Future<String, AppError> {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return .init(error: .noAvailableAPI)
        }
        guard let sceneDelegate = scene.delegate as? SceneDelegate else {
            return .init(error: .noAvailableAPI)
        }

        return .init { resolver in
            let vc = ChallengeVC(url: url) { result in
                resolver(result)
            }
            let nc = NavigationController()
            nc.navbarBackgroundColor = .tint
            nc.viewControllers = [vc]
            nc.modalPresentationStyle = .formSheet
            sceneDelegate.mainVC.present(nc, animated: true)
        }
    }
}
*/
