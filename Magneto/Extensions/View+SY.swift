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
    
    func alert(_ alert: Binding<Alert?>) -> some View {
        self.alert(
            alert.wrappedValue?.title ?? "",
            isPresented: Binding(
                get: { alert.wrappedValue != nil },
                set: { if !$0 { alert.wrappedValue = nil } }
            ),
            presenting: alert.wrappedValue
        ) { item in
            if let action = item.action {
                Button(action, role: item.destructive ? .destructive : nil) {
                    item.completion(true)
                }
            }
            Button(item.dismissTitle, role: .cancel) {
                item.completion(false)
            }
        } message: { item in
            if let message = item.message {
                Text(verbatim: message)
            }
        }
    }
    
    func accentNavigationBar() -> some View {
        return self
            .toolbarBackground(.accent, for: .navBarOrWindowBar)
            .toolbarBackgroundVisibility(.visible, for: .navBarOrWindowBar)
            .toolbarColorScheme(.dark, for: .navBarOrWindowBar)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
    }

    func listRowButtonStyle() -> some View {
        #if os(macOS)
        buttonStyle(.plain)
        #else
        self
        #endif
    }

    func toolbarLabelStyle() -> some View {
        #if os(macOS)
        labelStyle(.titleOnly)
        #else
        labelStyle(.iconOnly)
        #endif
    }
    
    func focusedSelection<Value: Hashable>(_ isFocused: FocusState<Bool>.Binding, selection: Binding<Value?>, first: @escaping () -> Value?) -> some View {
        // only show a selection while the list has the focus, and start on the first row
        focused(isFocused)
            .onChange(of: isFocused.wrappedValue) { _, isFocused in
                if isFocused {
                    if selection.wrappedValue == nil {
                        selection.wrappedValue = first()
                    }
                }
                else {
                    selection.wrappedValue = nil
                }
            }
    }
    
    func highlighted(_ enabled: Bool, padding: EdgeInsets) -> some View {
        self.background {
            RoundedRectangle(cornerRadius: 12)
                .fill(enabled ? Color.textAlt.opacity(0.15) : .clear)
                .padding(padding)
        }
    }
}

extension EdgeInsets {
    init(h: CGFloat, v: CGFloat) {
        self.init(top: v, leading: h, bottom: v, trailing: h)
    }
}

extension ToolbarPlacement {
    static var navBarOrWindowBar: ToolbarPlacement {
        #if os(macOS)
        return .windowToolbar
        #else
        return .navigationBar
        #endif
    }
}
