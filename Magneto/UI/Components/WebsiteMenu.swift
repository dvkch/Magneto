//
//  WebsiteMenu.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI

struct WebsiteMenu: View {
    @State var preferences: Preferences = .shared
    
    #if os(macOS)
    @State private var isFocusable = false
    #endif
    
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
        #if os(macOS)
        .focusable(isFocusable)
        .task {
            // not focusable at launch, so the window gives its initial focus to the search field instead
            try? await Task.sleep(for: .seconds(1))
            isFocusable = true
        }
        #endif
        .accessibilityLabel(S(.searchApi))
    }
}
