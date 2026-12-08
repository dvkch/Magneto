//
//  NavigationBarBackgroundModifier.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//

import SwiftUI

struct NavigationBarBackgroundModifier<Background: View>: ViewModifier {
    let background: Background
    @State private var containerTop: CGFloat = 0
    @State private var contentTop: CGFloat = 0
    @State private var overscroll: CGFloat = 0

    func body(content: Content) -> some View {
        VStack(spacing: 0) {
            // Workaround: iOS 26+ draws the large title under the bar's background (FB19434429).
            // Separating the content from the bar by 1pt keeps the title in the bar, above the content.
            Color.clear.frame(height: 1)
            content
        }
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            max(0, -(geometry.contentOffset.y + geometry.contentInsets.top))
        } action: { _, newValue in
            overscroll = newValue
        }
        // top of the content (the List)
        .background {
            Color.clear
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { contentTop = $0 }
        }
        // red layer, in front of the content, from the top of the container to the top of the List
        .overlay {
            background
                .frame(height: max(0, contentTop - containerTop) + overscroll)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { containerTop = $0 }
                .ignoresSafeArea(edges: .top)
                .allowsHitTesting(false)
        }
    }
}

extension View {
    func navigationBarBackground<Background: View>(@ViewBuilder _ background: () -> Background) -> some View {
        modifier(NavigationBarBackgroundModifier(background: background()))
    }
}
