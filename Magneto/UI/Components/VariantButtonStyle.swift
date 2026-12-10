//
//  VariantButtonStyle.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import SwiftUI

struct VariantButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote)
            .foregroundStyle(.textAlt)
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
            .background(Color.textAlt.opacity(configuration.isPressed ? 0.25 : 0), in: .rect(cornerRadius: 4))
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(.textAlt, lineWidth: 1))
            .padding(1) // keep border visible
    }
}
