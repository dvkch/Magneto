//
//  LoaderView.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import SwiftUI

struct LoaderView: View {
    enum Style {
        case inline(Color)
        case pagination
        case hud
    }

    let style: Style
    
    init(_ style: Style) {
        self.style = style
    }

    var body: some View {
        switch style {
        case .inline(let color):
            ProgressView()
                .progressViewStyle(.circular)
                #if os(macOS)
                .controlSize(.small)
                #endif
                .foregroundStyle(color)

        case .pagination:
            ProgressView()
                .progressViewStyle(.circular)

        case .hud:
            ProgressView()
                .progressViewStyle(.circular)
                .controlSize(.large)
                .padding(24)
                .background(.regularMaterial, in: .rect(cornerRadius: 16, style: .continuous))
        }
    }
}
