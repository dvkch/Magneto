//
//  AlertWithContent.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import SwiftUI

struct AlertWithContent<Content: View>: View {
    let title: String
    let isDismissable: Bool
    let dismiss: () -> Void
    @ViewBuilder let content: () -> Content

    private let cornerRadius: CGFloat = 32

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    if isDismissable {
                        dismiss()
                    }
                }

            VStack(spacing: 16) {
                Text(verbatim: title)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)

                content()

                Button(action: dismiss) {
                    Text(S(.actionClose))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .keyboardShortcut(.cancelAction)
                .disabled(!isDismissable)
            }
            .padding(20)
            .frame(maxWidth: 420)
            .clipShape(.rect(cornerRadius: cornerRadius, style: .continuous))
            .glassEffect(.regular, in: .rect(cornerRadius: cornerRadius, style: .continuous))
            .padding(16)
        }
    }
}
