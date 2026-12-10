//
//  ButtonRow.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import SwiftUI

struct ButtonRow: View {
    let title: String
    let subtitle: String?
    let icon: ImageResource
    let action: () -> Void

    init(title: String, subtitle: String? = nil, icon: ImageResource, action: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.action = action
    }

    var body: some View {
        #if os(macOS)
        Button(action: action) {
            Label(title, image: icon)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
        .help(subtitle ?? "")
        .frame(maxWidth: .infinity, alignment: .trailing)
        .listRowSeparator(.hidden)
        #else
        Button(action: action) {
            RowLabel(title: title, subtitle: subtitle) {
                IconView(icon, color: .textAlt, size: 20)
            }
        }
        #endif
    }
}
