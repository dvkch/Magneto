//
//  DiscoverClientsView.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import SwiftUI

struct DiscoverClientsView: View {
    @State private var discovery = ClientDiscovery()
    @State private var path: [Client] = []
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section(S(.discoverySectionFound)) {
                    ForEach(Array(discovery.addresses.enumerated()), id: \.element.stringRepresentation) { index, address in
                        let client = discovery.client(for: address)
                        ClientCell(client: client, forcedStatus: .online, disclosureIndex: index) {
                            path.append(client)
                        }
                        .listRowSeparator(platformValue(iOS: .automatic, macOS: index == 0 ? .hidden : .automatic), edges: .top)
                    }
                }
                
                Section {
                    Button {
                        path.append(Client(host: "", name: ""))
                    } label: {
                        RowLabel(title: S(.clientsAddcustomLine1), subtitle: S(.clientsAddcustomLine2)) {
                            IconView(.chevronRight(index: discovery.addresses.count), color: .textAlt)
                        }
                    }
                }
            }
            .safeAreaPadding(.top, 16)
            .animation(.default, value: discovery.addresses.map(\.stringRepresentation))
            .safeAreaInset(edge: .top, spacing: 0) {
                if !discovery.isFinished {
                    ProgressView(value: discovery.progress)
                        .progressViewStyle(BarProgressViewStyle())
                }
            }
            .navigationTitle(S(.discoveryTitle))
            .accentNavigationBar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Label(S(.actionClose), image: .xmark3)
                    }
                    .labelStyle(.iconOnly)
                    .tint(.textOnAccent)
                }
            }
            .navigationDestination(for: Client.self) { client in
                EditClientView(client: client) {
                    dismiss()
                }
            }
        }
        .onAppear {
            discovery.start()
        }
        .onDisappear {
            discovery.stop()
        }
    }
}
