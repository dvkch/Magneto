//
//  ClientsView.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI

struct ClientsView: View {
    @State var preferences: Preferences = .shared

    @State private var sortedClients: [Client] = []
    @State private var openedClient: Client?
    @State private var editedClient: Client?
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
                    RowLabel(title: S(.clientsCountAdd)) {
                        IconView(.network, color: .textAlt, size: 20)
                    }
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
        #if os(iOS)
        .fullScreenCover(item: $openedClient) { client in
            // TODO: safari
            SafariView(url: client.webURL)
                .ignoresSafeArea()
        }
        #endif
        .sheet(item: $editedClient) { client in
            NavigationStack {
                EditClientView(client: client)
            }
        }
        .sheet(isPresented: $isDiscovering) {
            DiscoverClientsView()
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
                alert = Alert(deleteClient: client) {
                    preferences.removeClient(client)
                }
            },
        ]
    }

    private func removeFinished(in client: Client) {
        isLoading = true
        Task {
            defer { isLoading = false }
            do throws(AppError) {
                let count = try await TransmissionAPI.shared.removeCompletedTorrents(in: client)
                if count > 0 {
                    alert = Alert(title: S(.torrentRemoved, count))
                }
            }
            catch {
                alert = Alert(title: error.localizedDescription)
            }
        }
    }
}
