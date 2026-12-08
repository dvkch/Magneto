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
    @ScaledMetric private var closeButtonSize: CGFloat = 44
    @ScaledMetric private var iconSize: CGFloat = 16

    private let clients = Preferences.shared.clients.sortedByAvailability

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

            VStack(spacing: 0) {
                header
                content
            }
            .frame(maxWidth: 420)
            .clipShape(RoundedRectangle(cornerRadius: 31, style: .continuous))
            .padding(1)
            .background(RoundedRectangle(cornerRadius: 32, style: .continuous).fill(.backAlt).stroke(.textAlt.opacity(0.3), lineWidth: 1))
            .padding(16)
        }
        .alert($alert)
    }

    // MARK: Header
    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            Text(verbatim: source.name ?? "")
                .font(.headline)
                .foregroundStyle(.textOnAccent)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: close) {
                Image(.close(index: 1))
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                    .foregroundStyle(.textOnAccent)
                    .frame(width: closeButtonSize, height: closeButtonSize)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .disabled(isLoading)
            .opacity(isLoading ? 0.5 : 1)
            .accessibilityLabel(S(.actionClose))
        }
        .padding(16)
        .background(.accent)
        .clipShape(.rect(bottomLeadingRadius: 16, bottomTrailingRadius: 16, style: .continuous))
    }

    // MARK: Content
    @ViewBuilder
    private var content: some View {
        if clients.isEmpty {
            VStack(spacing: 8) {
                Text(S(.errorTitleCannotAddTorrent))
                    .font(.headline)
                Text(S(.errorNoClientsSaved))
                    .foregroundStyle(.textAlt)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(16)
        }
        else {
            ViewThatFits(in: .vertical) {
                clientRows
                ScrollView { clientRows }
            }
            .glassEffect(.regular, in: .rect(cornerRadius: 20, style: .continuous))
            .padding(16)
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
                    accessory(for: client)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
        }
        .padding(.vertical, 4)
        .disabled(isLoading)
    }

    @ViewBuilder
    private func accessory(for client: Client) -> some View {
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
