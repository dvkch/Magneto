//
//  SuggestionsView.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//

import SwiftUI

struct SuggestionsView: View {
    let suggestions: [String]
    let submit: (String) -> Void
    let dismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            ViewThatFits(in: .vertical) {
                rows
                ScrollView { rows }
            }
            .glassEffect(.regular, in: .rect(cornerRadius: 20, style: .continuous))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            Spacer(minLength: 0)
        }
        .contentShape(.rect)
        .onTapGesture { dismiss() }
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(suggestions, id: \.self) { suggestion in
                Button {
                    submit(suggestion)
                } label: {
                    HStack(spacing: Metrics.Search.iconSpacing.rawValue) {
                        IconView(.clockArrowTriangleheadCounterclockwiseRotate90, color: .textAlt, size: Metrics.Search.iconSize.rawValue)
                        Text(verbatim: suggestion)
                            .foregroundStyle(.text)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, Metrics.Search.horizontalPadding.rawValue)
                    .padding(.vertical, 12)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .transition(.opacity)
            }
        }
        .padding(.vertical, 4)
    }
}
