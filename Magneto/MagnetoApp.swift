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
        #if os(macOS)
        Window("Magneto", id: "main") {
            content
        }
        .windowStyle(.hiddenTitleBar)
        #else
        WindowGroup {
            content
        }
        #endif
    }
    
    private var content: some View {
        NavigationStack {
            MainView()
        }
        .environment(\.openURL, OpenURLAction { url in
            // web pages in the in-app browser on iOS; magnets and torrent files go to their default app
            .systemAction(prefersInApp: url.scheme == "http" || url.scheme == "https")
        })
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
}
