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
                    }
                }
                
                Section {
                    Button {
                        path.append(Client(host: "", name: ""))
                    } label: {
                        HStack(spacing: 8) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(S(.clientsAddcustomLine1))
                                    .foregroundStyle(.text)
                                Text(S(.clientsAddcustomLine2))
                                    .foregroundStyle(.textAlt)
                                    .font(.footnote)
                            }
                            Spacer(minLength: 0)
                            IconView(.chevronRight(index: discovery.addresses.count), color: .textAlt)
                        }
                        .contentShape(.rect)
                    }
                }
            }
            .safeAreaPadding(.top, 16)
            .animation(.default, value: discovery.addresses.map(\.stringRepresentation))
            .safeAreaInset(edge: .top, spacing: 0) {
                if !discovery.isFinished {
                    ProgressView(value: discovery.progress)
                        .tint(.accent)
                }
            }
            .navigationTitle(S(.discoveryTitle))
            .navigationBarTitleDisplayMode(.inline)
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
