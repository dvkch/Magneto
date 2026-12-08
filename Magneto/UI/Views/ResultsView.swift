//
//  ResultsView.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//

import SwiftUI
import BrightFutures

struct ResultsView: View {
    let query: String
    let download: (TorrentSource) -> Void

    @State private var preferences = Preferences.shared
    @State private var pages: [[any SearchResult]] = []
    @State private var isLoading = false
    @State private var isResolvingPage = false
    @State private var openedURL: URL?
    @State private var alert: Alert?

    private struct LoadKey: Hashable {
        let query: String
        let api: SearchAPIKind
    }

    private var loadKey: LoadKey {
        LoadKey(query: query, api: preferences.searchAPI)
    }

    private var results: [any SearchResult] {
        pages.flatMap { $0 }
    }

    private var hasMorePages: Bool {
        pages.last?.isEmpty != true
    }

    var body: some View {
        List {
            if results.isNotEmpty {
                Section(S(.clientsSectionResults)) {
                    ForEach(results, id: \.id) { result in
                        ResultCell(result: result, query: query) { variant in
                            download(.result(result, variant))
                        } encounteredError: { error in
                            alert = Alert(title: S(.errorTitleCannotLoadResults), message: error.localizedDescription)
                        }
                        .contextMenu {
                            openButton(for: result)
                            shareLink(for: result)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            shareLink(for: result)
                                .labelStyle(.iconOnly)
                                .tint(.backAlt)
                            openButton(for: result)
                                .labelStyle(.iconOnly)
                                .tint(.accent)
                        }
                        .onAppear {
                            if result.id == results.last?.id {
                                loadNextPage()
                            }
                        }
                    }

                    if isLoading && !results.isEmpty {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .disabled(isResolvingPage)
        .overlay {
            if isLoading && results.isEmpty {
                ProgressView()
            } else if !isLoading && results.isEmpty {
                ContentUnavailableView {
                    Label(S(.clientsSectionNoresults(query)), image: .magnifyingglass)
                }
            }
        }
        .overlay {
            if isResolvingPage {
                ProgressView()
                    .controlSize(.large)
                    .padding(24)
                    .background(.regularMaterial, in: .rect(cornerRadius: 16, style: .continuous))
            }
        }
        .task(id: loadKey) {
            pages = []
            isLoading = false
            loadNextPage()
        }
        .fullScreenCover(item: $openedURL) { url in
            SafariView(url: url)
                .ignoresSafeArea()
        }
        .alert($alert)
    }

    // MARK: Actions
    private func openButton(for result: any SearchResult) -> some View {
        Button {
            Task {
                isResolvingPage = !result.pageURLAvailable
                defer { isResolvingPage = false }
                do {
                    openedURL = try await result.pageURL().async()
                }
                catch {
                    alert = Alert(title: error.localizedDescription)
                }
            }
        } label: {
            Label(S(.actionOpen), image: .magnifyingglass)
        }
    }

    private func shareLink(for result: any SearchResult) -> some View {
        ShareLink(item: ResultPageLink(result: result), preview: SharePreview(result.name)) {
            Label(S(.actionSharelink), image: .squareAndArrowUp)
        }
    }

    // MARK: Loading
    private func loadNextPage() {
        guard !isLoading, hasMorePages else { return }

        let key = loadKey
        let page = pages.count

        isLoading = true
        key.api.getResults(query: key.query, page: page).onComplete { result in
            // ignore a response for a query, a site or a page that's no longer current
            guard key == loadKey, page == pages.count else { return }

            isLoading = false
            switch result {
            case .success(let items):
                pages.append(items)
                if page == 0 {
                    Preferences.shared.addHistory(key.query)
                }
            case .failure(let error):
                alert = Alert(title: S(.errorTitleCannotLoadResults), message: error.localizedDescription)
            }
        }
    }
}
