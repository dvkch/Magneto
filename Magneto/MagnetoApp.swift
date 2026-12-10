//
//  MagnetoApp.swift
//  Magneto
//
//  Created by syan on 07/12/2026.
//

import SwiftUI

@main
struct MagnetoApp: App {
    #if canImport(UIKit)
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    #else
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    #endif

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
                if await AppAPI.shared.isUpdateAvailable() {
                    alert = .updateAvailable
                }
            }
        }
        #if os(macOS)
        .windowStyle(.hiddenTitleBar)
        #endif
    }
}
