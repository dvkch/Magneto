//
//  ClientsView.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI

struct ClientsView: View {
    @Environment(\.openURL) private var openURL

    @State var preferences: Preferences = .shared
    
    @State private var sortedClients: [Client] = []
    @State private var editedClient: Client?
    @State private var isDiscovering = false
    @State private var isLoading = false
    @State private var alert: Alert?
    @State private var selection: Selection?
    @FocusState private var isListFocused: Bool

    private enum Selection: Hashable {
        case client(String)
        case addClient
    }

    private let statusChangedPublisher = NotificationCenter.default.publisher(for: .hostStatusChanged)

    var body: some View {
        List(selection: platformValue(iOS: .constant(nil), macOS: $selection)) {
            ListSection(S(.clientsSectionClients)) {
                ForEach(sortedClients.enumerated(), id: \.element.id) { offset, client in
                    ClientCell(client: client, forcedStatus: nil, disclosureIndex: nil) {
                        openURL(client.webURL)
                    }
                    .padding(.vertical, Metrics.Cell.verticalPadding.rawValue)
                    .tag(Selection.client(client.id))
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
                ButtonRow(title: S(.clientsCountAdd), icon: .network) {
                    isDiscovering = true
                }
                .tag(Selection.addClient)
            }
        }
        #if os(macOS)
        .focusedSelection($isListFocused, selection: $selection) {
            sortedClients.first.map { .client($0.id) } ?? .addClient
        }
        .onKeyPress(.return) {
            switch selection {
            case .client:
                guard let client = client(for: selection) else { return .ignored }
                openURL(client.webURL)
            case .addClient:
                isDiscovering = true
            case nil:
                return .ignored
            }
            return .handled
        }
        .onDeleteCommand {
            if let client = client(for: selection) {
                askToDelete(client)
            }
        }
        #endif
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
                LoaderView(.hud)
            }
        }
        .sheet(item: $editedClient) { client in
            NavigationStack {
                EditClientView(client: client)
            }
            .presentationSizing(.form)
        }
        .sheet(isPresented: $isDiscovering) {
            DiscoverClientsView()
        }
        .alert($alert)
    }
    
    private func updateClients() {
        sortedClients = preferences.clients.sortedByAvailability
    }

    private func client(for selection: Selection?) -> Client? {
        guard case .client(let id) = selection else { return nil }
        return sortedClients.first { $0.id == id }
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
                askToDelete(client)
            },
        ]
    }

    private func askToDelete(_ client: Client) {
        alert = Alert(deleteClient: client) {
            preferences.removeClient(client)
        }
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
