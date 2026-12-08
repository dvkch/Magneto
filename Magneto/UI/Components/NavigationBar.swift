//
//  NavigationBar.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI

struct NavigationBar<Buttons: View, BottomView: View>: View {
    let title: String
    @ViewBuilder let buttons: () -> Buttons
    @ViewBuilder let bottomView: () -> BottomView

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 8) {
                buttons()
            }
            .frame(maxWidth: .infinity, alignment: .trailing)

            Text(verbatim: title)
                .font(.largeTitle.bold())
                .foregroundStyle(.textOnAccent)
                .padding(.top, 50)

            bottomView()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background {
            AnimatedCircles(color: .textOnAccent.opacity(0.3), circleSizeReference: 150)
                .blur(radius: 30)
                .background(.accent)
                .clipShape(.rect(bottomLeadingRadius: 16, bottomTrailingRadius: 16, style: .continuous))
                .ignoresSafeArea(edges: .top)
        }
    }
}
