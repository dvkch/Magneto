//
//  DownloadPopup.swift
//  Magneto
//
//  Created by syan on 09/12/2026.
//

import SwiftUI

struct DownloadPopup: View {
    let source: TorrentSource
    let close: () -> Void

    @Environment(\.openURL) private var openURL

    @State private var loadingClientID: String?
    @State private var addedClientIDs: Set<String> = []
    @State private var isOpeningInOtherApp = false
    @State private var alert: Alert?
    @State private var selection: Selection?
    @FocusState private var isFocused: Bool

    private enum Selection: Hashable {
        case openInOtherApp
        case client(String)
    }

    private var selectableRows: [Selection] {
        (Self.canOpenInOtherApp ? [.openInOtherApp] : []) + clients.map { .client($0.id) }
    }

    private let clients = Preferences.shared.clients.sortedByAvailability

    private static var canOpenInOtherApp: Bool {
        #if os(macOS)
        return true
        #else
        return false
        #endif
    }

    private var isLoading: Bool {
        loadingClientID != nil || isOpeningInOtherApp
    }

    var body: some View {
        AlertWithContent(title: source.name ?? "", isDismissable: !isLoading, dismiss: close) {
            content
        }
        .alert($alert)
    }

    @ViewBuilder
    private var content: some View {
        if clients.isEmpty && !Self.canOpenInOtherApp {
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
                rows
                ScrollView { rows }
            }
            .background(.backAlt, in: .rect(cornerRadius: 20, style: .continuous))
            .clipShape(.rect(cornerRadius: 20, style: .continuous))
            #if os(macOS)
            .focusable()
            .focusEffectDisabled()
            .focusedSelection($isFocused, selection: $selection) {
                selectableRows.first
            }
            .onKeyPress(keys: [.upArrow, .downArrow, .return]) { press in
                guard !isLoading else { return .handled }
                if press.key == .return {
                    perform(selection)
                }
                else {
                    selection = selectableRows.element(movingFrom: selection, by: press.key == .downArrow ? 1 : -1)
                }
                return .handled
            }
            .onAppear {
                isFocused = true
            }
            #endif
        }
    }

    private var rows: some View {
        VStack(spacing: 0) {
            if Self.canOpenInOtherApp {
                openInOtherAppRow
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .highlighted(selection == .openInOtherApp, padding: .init(h: 8, v: 5))
            }

            ForEach(clients.enumerated(), id: \.element.id) { offset, client in
                if offset > 0 || Self.canOpenInOtherApp {
                    Divider()
                        .padding(.leading, 16)
                }
                HStack(spacing: 8) {
                    ClientCell(client: client, forcedStatus: nil, disclosureIndex: nil) {
                        add(to: client)
                    }

                    if loadingClientID == client.id {
                        LoaderView(.inline(.textAlt))
                            .accessibilityLabel(S(.torrentLoading))
                            .transition(.opacity)
                    }
                    else if addedClientIDs.contains(client.id) {
                        IconView(.tick, color: .seeder)
                            .accessibilityLabel(S(.torrentAdded))
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .highlighted(selection == .client(client.id), padding: .init(h: 8, v: 5))
            }
        }
        .buttonStyle(.plain)
        .padding(.vertical, 4)
        .disabled(isLoading)
    }

    private var openInOtherAppRow: some View {
        Button {
            openInOtherApp()
        } label: {
            RowLabel(title: S(.clientsOpenurlLine1), subtitle: S(.clientsOpenurlLine2)) {
                IconView(.arrowshapeTurnUpRight, color: .trafficGreen)
            } trailing: {
                if isOpeningInOtherApp {
                    LoaderView(.inline(.textAlt))
                        .accessibilityLabel(S(.torrentLoading))
                        .transition(.opacity)
                }
            }
        }
    }

    // MARK: Actions
    private func perform(_ selection: Selection?) {
        switch selection {
        case .openInOtherApp:
            openInOtherApp()
        case .client(let id):
            if let client = clients.first(where: { $0.id == id }) {
                add(to: client)
            }
        case nil:
            break
        }
    }

    private func add(to client: Client) {
        withAnimation(.easeOut(duration: 0.2)) {
            loadingClientID = client.id
        }

        Task {
            do throws(AppError) {
                let torrent = try await source.get()
                try await TransmissionAPI.shared.addTorrent(torrent, to: client)
                withAnimation(.easeOut(duration: 0.2)) {
                    loadingClientID = nil
                    addedClientIDs.insert(client.id)
                }
            }
            catch {
                withAnimation(.easeOut(duration: 0.2)) {
                    loadingClientID = nil
                }
                alert = Alert(title: S(.errorTitleCannotAddTorrent), error: error.isOfflineError ? .clientOffline : error)
            }
        }
    }

    private func openInOtherApp() {
        withAnimation(.easeOut(duration: 0.2)) {
            isOpeningInOtherApp = true
        }

        Task {
            do throws(AppError) {
                let torrent = try await source.get()
                withAnimation(.easeOut(duration: 0.2)) {
                    isOpeningInOtherApp = false
                }
                openURL(Self.openableURL(for: torrent))
                close()
            }
            catch {
                withAnimation(.easeOut(duration: 0.2)) {
                    isOpeningInOtherApp = false
                }
                alert = Alert(title: S(.errorTitleCannotAddTorrent), error: error)
            }
        }
    }

    /// A magnet link opens as is; a torrent file is written to a temporary .torrent file so the default app can open it.
    private static func openableURL(for torrent: Torrent) -> URL {
        switch torrent {
        case .url(let url):
            return url

        case .base64(let url, let base64):
            guard let data = Data(base64Encoded: base64) else { return url }
            let fileURL = FileManager.default.temporaryDirectory.appending(component: url.absoluteString.sha256String + ".torrent")
            do {
                try data.write(to: fileURL)
                return fileURL
            }
            catch {
                return url
            }
        }
    }
}
