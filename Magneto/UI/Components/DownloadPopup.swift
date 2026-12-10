//
//  DownloadPopup.swift
//  Magneto
//
//  Created by syan on 09/12/2026.
//

import SwiftUI
import BrightFutures

struct DownloadPopup: View {
    let source: TorrentSource
    let close: () -> Void

    @State private var loadingClientID: String?
    @State private var addedClientIDs: Set<String> = []
    @State private var alert: Alert?
    @ScaledMetric private var iconSize: CGFloat = 16

    private let clients = Preferences.shared.clients.sortedByAvailability
    private let cornerRadius: CGFloat = 32

    private var isLoading: Bool {
        loadingClientID != nil
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    if !isLoading {
                        close()
                    }
                }

            VStack(spacing: 16) {
                Text(verbatim: source.name ?? "")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)

                content
                
                Button(action: close) {
                    Text(S(.actionClose))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .disabled(isLoading)
            }
            .padding(20)
            .frame(maxWidth: 420)
            .clipShape(.rect(cornerRadius: cornerRadius, style: .continuous))
            .glassEffect(.regular, in: .rect(cornerRadius: cornerRadius, style: .continuous))
            .padding(16)
        }
        .alert($alert)
    }

    @ViewBuilder
    private var content: some View {
        if clients.isEmpty {
            VStack(spacing: 8) {
                Text(S(.errorTitleCannotAddTorrent))
                    .font(.subheadline.bold())
                Text(S(.errorNoClientsSaved))
                    .font(.subheadline)
                    .foregroundStyle(.textAlt)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
        }
        else {
            ViewThatFits(in: .vertical) {
                clientRows
                ScrollView { clientRows }
            }
            .background(.backAlt, in: .rect(cornerRadius: 20, style: .continuous))
            .clipShape(.rect(cornerRadius: 20, style: .continuous))
        }
    }

    private var clientRows: some View {
        VStack(spacing: 0) {
            ForEach(clients.enumerated(), id: \.element.id) { offset, client in
                if offset > 0 {
                    Divider()
                        .padding(.leading, 16)
                }
                HStack(spacing: 8) {
                    ClientCell(client: client, forcedStatus: nil, disclosureIndex: nil) {
                        add(to: client)
                    }

                    if loadingClientID == client.id {
                        ProgressView()
                            .transition(.opacity)
                    }
                    else if addedClientIDs.contains(client.id) {
                        Image(.tick)
                            .resizable()
                            .scaledToFit()
                            .frame(width: iconSize, height: iconSize)
                            .foregroundStyle(.seeder)
                            .transition(.opacity)
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
        }
        .padding(.vertical, 4)
        .disabled(isLoading)
    }

    // MARK: Actions
    private func add(to client: Client) {
        withAnimation(.easeOut(duration: 0.2)) {
            loadingClientID = client.id
        }

        source.get()
            .flatMap { torrent in TransmissionAPI.shared.addTorrent(torrent, to: client) }
            .onComplete { result in
                withAnimation(.easeOut(duration: 0.2)) {
                    loadingClientID = nil
                    if case .success = result {
                        addedClientIDs.insert(client.id)
                    }
                }
                if case .failure(let error) = result {
                    alert = Alert(
                        title: S(.errorTitleCannotAddTorrent),
                        message: (error.isOfflineError ? AppError.clientOffline : error).localizedDescription
                    )
                }
            }
    }
}
