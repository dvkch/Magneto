//
//  UpdateAlert.swift
//  Magneto
//
//  Created by syan on 09/12/2026.
//

import SwiftUI

struct UpdateAlert: ViewModifier {
    @Binding var isPresented: Bool
    @Environment(\.openURL) private var openURL

    func body(content: Content) -> some View {
        content
            .alert(S(.alertUpdateTitle), isPresented: $isPresented) {
                Button(S(.actionCancel), role: .cancel) {}
                Button(S(.actionUpdate)) {
                    openURL(AppAPI.updateURL)
                }
            } message: {
                Text(S(.alertUpdateMessage))
            }
    }
}

extension View {
    func updateAlert(isPresented: Binding<Bool>) -> some View {
        modifier(UpdateAlert(isPresented: isPresented))
    }
}
