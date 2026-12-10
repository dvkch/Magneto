//
//  WebsiteMenu.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI

struct WebsiteMenu: View {
    @State var preferences: Preferences = .shared
    
    var body: some View {
        Menu {
            Picker(S(.searchApi), selection: $preferences.searchAPI) {
                ForEach(SearchAPIKind.allCases, id: \.self) { kind in
                    Label {
                        Text(verbatim: kind.title)
                    } icon: {
                        kind.icon.forcingSize(platformValue(iOS: nil, macOS: .init(width: 16, height: 16)))
                    }
                    .tag(kind)
                }
            }
            .pickerStyle(.inline)
        } label: {
            IconView(preferences.searchAPI.icon, color: .textOnAccent, size: platformValue(iOS: 24, macOS: 20))
        }
        .menuStyle(.button)
        .buttonStyle(.glass)
        .buttonBorderShape(platformValue(iOS: .circle, macOS: .capsule))
        .accessibilityLabel(S(.searchApi))
    }
}
