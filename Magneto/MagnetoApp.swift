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
    @State private var isUpdateAvailable = false

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                MainView()
            }
            .sheet(item: $challenges.visible) { challenge in
                ChallengeSheet(challenge: challenge)
            }
            .authenticationAlert(authentication)
            .updateAlert(isPresented: $isUpdateAvailable)
            .task {
                isUpdateAvailable = (try? await AppAPI.shared.isUpdateAvailable().async()) ?? false
            }
            .onAppear {
                // warmup the keyboard too
                let field = UITextField()
                field.becomeFirstResponder()
                field.resignFirstResponder()
            }
            .onOpenURL { url in
                // TODO: handle opened URL
            }
        }
    }
}
