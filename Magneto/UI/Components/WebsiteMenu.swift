//
//  WebsiteMenu.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//

import SwiftUI

struct WebsiteMenu: View {
    @State var preferences: Preferences = .shared
    
    var body: some View {
        Menu {
            Section(S(.searchApi)) {
                Picker(S(.searchApi), selection: $preferences.searchAPI) {
                    ForEach(SearchAPIKind.allCases, id: \.self) { kind in
                        Label {
                            Text(verbatim: kind.title)
                        } icon: {
                            Image(kind.icon)
                        }
                        .tag(kind)
                    }
                }
                .pickerStyle(.inline)
            }
        } label: {
            Image(preferences.searchAPI.icon)
                .resizable()
                .scaledToFit()
                .padding(4)
                .foregroundStyle(.textOnAccent)
                .frame(width: 32, height: 32)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .accessibilityLabel(S(.searchApi))
    }
}
