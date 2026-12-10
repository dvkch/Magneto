//
//  SearchField.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI

import SwiftUI

struct SearchField: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    var prompt: String = S(.placeholderSearch)
    var onSubmit: (String) -> Void = { _ in }

    @Namespace private var glassNamespace
    @ScaledMetric private var height: CGFloat = platformValue(iOS: 44, macOS: 32)

    private var showsCloseButton: Bool {
        isFocused.wrappedValue || !text.isEmpty
    }
    
    var body: some View {
        GlassEffectContainer(spacing: 8) {
            HStack(spacing: 8) {
                HStack(spacing: Metrics.Search.iconSpacing.rawValue) {
                    IconView(.magnifyingglass, color: .textOnAccent.opacity(0.7), size: Metrics.Search.iconSize.rawValue)

                    TextField(prompt, text: $text)
                        .textFieldStyle(.plain)
                        .focusEffectDisabled()
                        .tint(.textOnAccent)
                        .focused(isFocused)
                        .submitLabel(.search)
                        .autocorrectionDisabled()
                        .onSubmit { onSubmit(text) }
                }
                .padding(.horizontal, Metrics.Search.horizontalPadding.rawValue)
                .frame(height: height)
                .glassEffect(.regular.interactive(), in: .capsule)
                .glassEffectID("field", in: glassNamespace)

                if showsCloseButton {
                    Button {
                        text = ""
                        isFocused.wrappedValue = false
                    } label: {
                        IconView(.close(index: 0), color: .textOnAccent.opacity(0.7), size: platformValue(iOS: 16, macOS: 12))
                            .frame(width: height, height: height)
                            .contentShape(.circle)
                    }
                    .buttonStyle(.plain)
                    .glassEffect(.regular.interactive(), in: .circle)
                    .glassEffectID("close", in: glassNamespace)
                    .accessibilityLabel(S(.actionClose))
                }
            }
        }
        .animation(.smooth, value: showsCloseButton)
    }
}
