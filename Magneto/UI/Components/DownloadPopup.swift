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

    @State private var mode: Mode = .clients
    @ScaledMetric private var closeButtonSize: CGFloat = 44
    @ScaledMetric private var closeIconSize: CGFloat = 16

    private enum Mode: Equatable {
        case clients, loading(Client), success(Client, String), failure(Client, String)

        var clients: [Client] {
            switch self {
            case .clients: Preferences.shared.clients.sortedByAvailability
            case .loading(let client), .success(let client, _), .failure(let client, _): [client]
            }
        }
    }

    private var canClose: Bool {
        switch mode {
        case .clients, .success: true
        case .loading, .failure: false
        }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    if canClose {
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
                    .frame(width: closeIconSize, height: closeIconSize)
                    .foregroundStyle(.textOnAccent)
                    .frame(width: closeButtonSize, height: closeButtonSize)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .disabled(!canClose)
            .opacity(canClose ? 1 : 0.5)
            .accessibilityLabel(S(.actionClose))
        }
        .padding(16)
        .background(.accent)
        .clipShape(.rect(bottomLeadingRadius: 16, bottomTrailingRadius: 16, style: .continuous))
    }

    // MARK: Content
    private var content: some View {
        VStack(spacing: 12) {
            if mode.clients.isEmpty {
                VStack(spacing: 8) {
                    Text(S(.errorTitleCannotAddTorrent))
                        .font(.headline)
                    Text(S(.errorNoClientsSaved))
                        .foregroundStyle(.textAlt)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
            else {
                rows
                    .glassEffect(.regular, in: .rect(cornerRadius: 20, style: .continuous))
            }

            status
        }
        .frame(maxWidth: .infinity)
        .padding(16)
    }

    @ViewBuilder
    private var rows: some View {
        if mode == .clients {
            ViewThatFits(in: .vertical) {
                clientRows(tappable: true)
                ScrollView { clientRows(tappable: true) }
            }
        }
        else {
            clientRows(tappable: false)
        }
    }

    @ViewBuilder
    private var status: some View {
        switch mode {
        case .clients:
            EmptyView()

        case .loading:
            HStack(spacing: 8) {
                ProgressView()
                Text(S(.torrentLoading))
            }
            .transition(.opacity)

        case .success(_, let message), .failure(_, let message):
            Text(verbatim: message)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .transition(.opacity)
        }
    }

    private func clientRows(tappable: Bool) -> some View {
        VStack(spacing: 0) {
            ForEach(mode.clients.enumerated(), id: \.element.id) { offset, client in
                if offset > 0 {
                    Divider()
                        .padding(.leading, 16)
                }
                ClientCell(client: client, forcedStatus: nil, disclosureIndex: nil) {
                    if tappable {
                        add(to: client)
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: Actions
    private func setMode(_ newMode: Mode) {
        withAnimation(.easeOut(duration: 0.25)) {
            mode = newMode
        }
    }

    private func add(to client: Client) {
        setMode(.loading(client))

        source.get()
            .flatMap { torrent in TransmissionAPI.shared.addTorrent(torrent, to: client) }
            .onSuccess { message in
                var text = S(.torrentSuccess)
                if let message, !message.isEmpty {
                    text += "\n\n" + S(.torrentSuccessMessagefrom(client.name)) + message
                }
                setMode(.success(client, text))
            }
            .onFailure { error in
                setMode(.failure(client, (error.isOfflineError ? AppError.clientOffline : error).localizedDescription))
                Task {
                    try? await Task.sleep(for: .seconds(3))
                    if case .failure = mode {
                        setMode(.clients)
                    }
                }
            }
    }
}
