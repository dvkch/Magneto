//
//  MainView.swift
//  Magneto
//
//  Created by syan on 07/12/2026.
//

import SwiftUI

struct MainView: View {
    @State var preferences: Preferences = .shared
    
    var body: some View {
        List {
            Section(S(.clientsSectionClients)) {
                ForEach(preferences.clients) { client in
                    NavigationLink {
                        SafariView(url: client.webURL)
                    } label: {
                        ClientCell(client: client, forcedStatus: nil, disclosureIndex: nil)
                    }
                }
            }
        }
        .backgroundStyle(.back)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
