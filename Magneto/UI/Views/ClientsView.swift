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

    @State private var sortedClients: [Client] = []
    @State private var openedClient: Client?
    @State private var editedClient: Client?
    @State private var clientToDelete: Client?
    @State private var isDiscovering = false
    @State private var isLoading = false
    @State private var alert: Alert?

    private let statusChangedPublisher = NotificationCenter.default.publisher(for: .hostStatusChanged)

    var body: some View {
        List {
            Section(S(.clientsSectionClients)) {
                ForEach(sortedClients) { client in
                    ClientCell(client: client, forcedStatus: nil, disclosureIndex: nil) {
                        openedClient = client
                    }
                    .contextMenu {
                        ForEach(actions(for: client), id: \.title) {
                            $0.button(forSwipe: false)
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        ForEach(actions(for: client).reversed(), id: \.title) {
                            $0.button(forSwipe: true).labelStyle(.iconOnly)
                        }
                    }
                }
            }
            
            Section {
                Button {
                    isDiscovering = true
                } label: {
                    HStack(spacing: 8) {
                        Text(S(.clientsCountAdd))
                            .foregroundStyle(.text)
                        Spacer(minLength: 0)
                        Image(.network)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .foregroundStyle(.textAlt)
                    }
                    .contentShape(.rect)
                }
            }
        }
        .onAppear() {
            updateClients()
        }
        .onReceive(statusChangedPublisher) { notif in
            updateClients()
        }
        .onChange(of: preferences.clients) {
            updateClients()
        }
        .animation(.default, value: sortedClients)
        .disabled(isLoading)
        .overlay {
            if isLoading {
                ProgressView()
                    .controlSize(.large)
                    .padding(24)
                    .background(.regularMaterial, in: .rect(cornerRadius: 16, style: .continuous))
            }
        }
        .fullScreenCover(item: $openedClient) { client in
            SafariView(url: client.webURL)
                .ignoresSafeArea()
        }
        .sheet(item: $editedClient) { client in
            NavigationStack {
                EditClientView(client: client)
            }
        }
        .sheet(isPresented: $isDiscovering) {
            DiscoverClientsView()
        }
        .alert(
            S(.alertClientDeleteTitle),
            isPresented: Binding(
                get: { clientToDelete != nil },
                set: { if !$0 { clientToDelete = nil } }
            ),
            presenting: clientToDelete
        ) { client in
            Button(S(.actionCancel), role: .cancel) {}
            Button(S(.actionDelete), role: .destructive) {
                preferences.removeClient(client)
            }
        } message: { client in
            Text(verbatim: S(.alertClientDeleteMessage(client.name)))
        }
        .alert($alert)
    }
    
    private func updateClients() {
        sortedClients = preferences.clients.sortedByAvailability
    }
    
    // MARK: Actions
    private func actions(for client: Client) -> [Action] {
        [
            Action(title: S(.actionRemovefinished), icon: .tray, color: .backAlt) {
                removeFinished(in: client)
            },
            Action(title: S(.actionEdit), icon: .pencil, color: .accent) {
                editedClient = client
            },
            Action(title: S(.actionDelete), icon: .trash, color: .leecher, destructive: true) {
                clientToDelete = client
            },
        ]
    }

    private func removeFinished(in client: Client) {
        isLoading = true
        TransmissionAPI.shared.removeCompletedTorrents(in: client).onComplete { result in
            isLoading = false
            switch result {
            case .success(let count):
                if count > 0 {
                    alert = Alert(title: S(.torrentRemoved, count))
                }
            case .failure(let error):
                alert = Alert(title: error.localizedDescription)
            }
        }
    }
}
