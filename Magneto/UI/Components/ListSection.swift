//
//  ListSection.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import SwiftUI

struct ListSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    init(_ title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }

    var body: some View {
        #if os(macOS)
        // a real section header comes with a separator under it that can't be hidden on macOS
        Section {
            Text(verbatim: title)
                .font(.subheadline.weight(.semibold))
                .textCase(.uppercase)
                .padding(.bottom, 8)
                .foregroundStyle(.textAlt)
                .listRowSeparator(.hidden)
            content()
        }
        #else
        Section(title) {
            content()
        }
        #endif
    }
}
