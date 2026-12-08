//
//  ViewRouter.swift
//  Magneto
//
//  Created by Stanislas Chevallier on 23/09/2020.
//  Copyright © 2020 Syan.
//

import UIKit

class ViewRouter {

    // MARK: Init
    static let shared = ViewRouter()

    private init() {
    }

    // MARK: Finding views
    private func mainVC(in scene: UIWindowScene) -> MainVC? {
        guard let delegate = scene.delegate as? SceneDelegate else { return nil }
        return delegate.mainVC
    }

    // MARK: Routes
    func handleUpdateCheck(in scene: UIWindowScene) {
        let currentBuild = Int(Bundle.main.buildVersion) ?? 0
        AppAPI.shared.getLatestBuildNumber()
            .onSuccess { (distBuildNumber) in
                guard distBuildNumber > currentBuild else { return }

                let alert = UIAlertController(title: S(.alertUpdateTitle), message: S(.alertUpdateMessage), preferredStyle: .alert)
                alert.addAction(title: S(.actionUpdate), style: .default) { _ in
                    #if targetEnvironment(macCatalyst)
                    let url = URL(string: "https://github.com/dvkch/Magneto/releases/")!
                    #else
                    let url = URL(string: "https://ota.syan.me/")!
                    #endif
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
                alert.addAction(title: S(.actionCancel), style: .cancel, handler: nil)
                self.mainVC(in: scene)?.present(alert, animated: true, completion: nil)
            }
            .onFailure { (error) in
                Log.e(.update, "Couldn't download dist plist: \(error)")
            }
    }
}
