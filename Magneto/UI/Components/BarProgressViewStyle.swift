//
//  BarProgressViewStyle.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import SwiftUI

struct BarProgressViewStyle: ProgressViewStyle {
    func makeBody(configuration: Configuration) -> some View {
        Rectangle()
            .fill(.accent)
            .scaleEffect(x: configuration.fractionCompleted ?? 0, anchor: .leading)
            .frame(maxWidth: .infinity)
            .frame(height: 3)
            .animation(.default, value: configuration.fractionCompleted)
    }
}
