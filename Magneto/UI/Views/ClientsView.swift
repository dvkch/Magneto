//
//  ClientsView.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//

import SwiftUI

struct ClientsView: View {
    @State var preferences: Preferences = .shared
    @State private var openedClient: Client?

    var body: some View {
        List {
            Section(S(.clientsSectionClients)) {
                ForEach(preferences.clients) { client in
                    ClientCell(client: client, forcedStatus: nil, disclosureIndex: nil) {
                        openedClient = client
                    }
                }
            }
        }
        .safeAreaPadding(.top, 16)
        .fullScreenCover(item: $openedClient) { client in
            SafariView(url: client.webURL)
                .ignoresSafeArea()
        }
    }
}
