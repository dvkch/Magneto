//
//  AppDelegate.swift
//  Magneto
//
//  Created by syan on 28/11/2018.
//

import Disco
import Network
import WebKit

// TODO: pull data from Hapier, if it errors with a 'server not found' then try locally (or the opposite?)

#if canImport(UIKit)
import UIKit

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        appDidFinishLaunchingWithOptions()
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

#else
import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        appDidFinishLaunchingWithOptions()
    }
}
#endif

@MainActor
extension AppDelegate {
    private func appDidFinishLaunchingWithOptions() {
        HostnameResolver.shared.start()
        HostStatusManager.shared.start()
        self.updateObservedHosts()
        NotificationCenter.default.addObserver(self, selector: #selector(clientsChanged), name: .clientsChanged, object: nil)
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
    }

    @objc private func clientsChanged() {
        updateObservedHosts()
    }

    private func updateObservedHosts() {
        HostStatusManager.shared.hosts = Preferences.shared.clients.map { .init(host: $0.host, port: $0.portOrDefault) }
    }
}
