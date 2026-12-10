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
    @State private var selection: Selection?
    @FocusState private var isListFocused: Bool
    @Environment(\.dismiss) private var dismiss

    private enum Selection: Hashable {
        case address(String)
        case custom
    }

    var body: some View {
        NavigationStack(path: $path) {
            List(selection: platformValue(iOS: .constant(nil), macOS: $selection)) {
                ListSection(S(.discoverySectionFound)) {
                    ForEach(Array(discovery.addresses.enumerated()), id: \.element.stringRepresentation) { index, address in
                        let client = discovery.client(for: address)
                        ClientCell(client: client, forcedStatus: .online, disclosureIndex: index) {
                            path.append(client)
                        }
                        .padding(.vertical, Metrics.Cell.verticalPadding.rawValue)
                        .tag(Selection.address(address.stringRepresentation))
                    }
                }
                
                Section {
                    ButtonRow(title: S(.clientsAddcustomLine1), subtitle: S(.clientsAddcustomLine2), icon: .pencil) {
                        path.append(Client(host: "", name: ""))
                    }
                    .tag(Selection.custom)
                }
            }
            #if os(macOS)
            .focusedSelection($isListFocused, selection: $selection) {
                discovery.addresses.first.map { .address($0.stringRepresentation) } ?? .custom
            }
            .onKeyPress(.return) {
                switch selection {
                case .address(let id):
                    guard let address = discovery.addresses.first(where: { $0.stringRepresentation == id }) else { return .ignored }
                    path.append(discovery.client(for: address))
                case .custom:
                    path.append(Client(host: "", name: ""))
                case nil:
                    return .ignored
                }
                return .handled
            }
            #endif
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
                    .toolbarLabelStyle()
                    .tint(.textOnAccent)
                }
            }
            .navigationDestination(for: Client.self) { client in
                EditClientView(client: client) {
                    dismiss()
                }
            }
        }
        .presentationSizing(.form)
        .onAppear {
            discovery.start()
        }
        .onDisappear {
            discovery.stop()
        }
    }
}
