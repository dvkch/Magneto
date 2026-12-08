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
    @ScaledMetric private var iconSize: CGFloat = Metrics.Search.iconSize.rawValue
    @ScaledMetric private var height: CGFloat = 44

    private var showsCloseButton: Bool {
        isFocused.wrappedValue || !text.isEmpty
    }
    
    var body: some View {
        GlassEffectContainer(spacing: 8) {
            HStack(spacing: 8) {
                HStack(spacing: Metrics.Search.iconSpacing.rawValue) {
                    icon(.magnifyingglass)

                    TextField(prompt, text: $text)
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
                        icon(.close(index: 0))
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

    private func icon(_ resource: ImageResource) -> some View {
        Image(resource)
            .resizable()
            .scaledToFit()
            .frame(width: iconSize, height: iconSize)
            .foregroundStyle(.textOnAccent.opacity(0.7))
    }
}
