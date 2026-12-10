//
//  MagnetoApp.swift
//  Magneto
//
//  Created by syan on 07/12/2026.
//

import SwiftUI

@main
struct BzzBzzApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @State private var challenges = ChallengeCenter.shared
    @State private var authentication = AuthenticationCenter.shared
    @State private var alert: Alert?

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                MainView()
            }
            .sheet(item: $challenges.visible) { challenge in
                ChallengeSheet(challenge: challenge)
            }
            .authenticationAlert(authentication)
            .alert($alert)
            .task {
                if (try? await AppAPI.shared.isUpdateAvailable().async()) == true {
                    alert = .updateAvailable
                }
            }
            .onAppear {
                // warmup the keyboard too
                let field = UITextField()
                field.becomeFirstResponder()
                field.resignFirstResponder()
            }
        }
    }
}
