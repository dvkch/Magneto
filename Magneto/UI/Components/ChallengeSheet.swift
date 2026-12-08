//
//  ChallengeSheet.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI
import WebKit

struct ChallengeSheet: View {
    let challenge: Challenge

    var body: some View {
        NavigationStack {
            WebView(challenge.page)
                .navigationTitle(S(.webkitTitle))
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(.accent, for: .navigationBar)
                .toolbarBackgroundVisibility(.visible, for: .navigationBar)
                .toolbarColorScheme(.dark, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(S(.webkitCancel)) {
                            challenge.finish(.failure(.cancelled))
                        }
                        .tint(.textOnAccent)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(S(.webkitFinish)) {
                            challenge.finish(.success(challenge.html ?? ""))
                        }
                        .tint(.textOnAccent)
                    }
                }
        }
        .interactiveDismissDisabled()
    }
}
