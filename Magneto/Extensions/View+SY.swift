//
//  View+SY.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI

extension View {
    func confirmationDialog<T, Actions: View>(
        _ title: String,
        item: Binding<T?>,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: @escaping (T) -> Actions
    ) -> some View {
        confirmationDialog(
            title,
            isPresented: Binding(
                get: { item.wrappedValue != nil },
                set: { if !$0 { item.wrappedValue = nil } }
            ),
            titleVisibility: titleVisibility,
            presenting: item.wrappedValue,
            actions: actions
        )
    }

    func confirmationDialog<T, Actions: View, Message: View>(
        _ title: String,
        item: Binding<T?>,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: @escaping (T) -> Actions,
        @ViewBuilder message: @escaping (T) -> Message
    ) -> some View {
        confirmationDialog(
            title,
            isPresented: Binding(
                get: { item.wrappedValue != nil },
                set: { if !$0 { item.wrappedValue = nil } }
            ),
            titleVisibility: titleVisibility,
            presenting: item.wrappedValue,
            actions: actions,
            message: message
        )
    }
    
    func alert(_ info: Binding<Alert?>) -> some View {
        alert(
            info.wrappedValue?.title ?? "",
            isPresented: Binding(
                get: { info.wrappedValue != nil },
                set: { if !$0 { info.wrappedValue = nil } }
            ),
            presenting: info.wrappedValue
        ) { _ in
            Button(S(.actionClose), role: .cancel) {}
        } message: { info in
            if let message = info.message {
                Text(verbatim: message)
            }
        }
    }
    
    func accentNavigationBar() -> some View {
        self
            .toolbarBackground(.accent, for: .navigationBar)
            .toolbarBackgroundVisibility(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
