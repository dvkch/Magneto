//
//  MainView.swift
//  Magneto
//
//  Created by syan on 07/12/2026.
//

import SwiftUI

struct MainView: View {
    @State var preferences: Preferences = .shared
    @State private var openedClient: Client?
    
    var body: some View {
        List {
            Section(S(.clientsSectionClients)) {
                ForEach(preferences.clients) { client in
                    Button {
                        openedClient = client
                    } label: {
                        ClientCell(client: client, forcedStatus: nil, disclosureIndex: nil)
                    }
                }
            }
        }
        .navigationTitle(Text(verbatim: "Magneto"))
        .navigationBarBackground {
            AnimatedCircles(color: .textOnAccent.opacity(0.3), circleSizeReference: 150)
                .blur(radius: 30)
                .background(.accent)
                .clipShape(.rect(bottomLeadingRadius: 16, bottomTrailingRadius: 16, style: .continuous))
        }
        .backgroundStyle(.back)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .fullScreenCover(item: $openedClient) { client in
            SafariView(url: client.webURL)
                .ignoresSafeArea()
        }
    }
}
