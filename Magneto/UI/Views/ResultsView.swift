//
//  ResultsView.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI

struct ResultsView: View {
    let query: String
    let download: (TorrentSource) -> Void

    @Environment(\.openURL) private var openURL

    @State private var preferences = Preferences.shared
    @State private var pages: [[any SearchResult]] = []
    @State private var isLoading = false
    @State private var isResolvingPage = false
    @State private var alert: Alert?
    @State private var selection: UUID?
    @FocusState private var isListFocused: Bool
    @State private var activation: Activation?

    private struct LoadKey: Hashable {
        let query: String
        let api: SearchAPIKind
    }

    /// Asks one cell to run its main action; the token makes each request distinct.
    private struct Activation: Equatable {
        let resultID: UUID
        let token = UUID()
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
        List(selection: platformValue(iOS: .constant(nil), macOS: $selection)) {
            if results.isNotEmpty {
                ListSection(S(.clientsSectionResults)) {
                    ForEach(results.enumerated(), id: \.element.id) { offset, result in
                        ResultCell(result: result, query: query, activation: activation?.resultID == result.id ? activation?.token : nil) { variant in
                            download(.result(result, variant))
                        } encounteredError: { error in
                            alert = Alert(title: S(.errorTitleCannotLoadResults), error: error)
                        }
                        .padding(.vertical, Metrics.Cell.verticalPadding.rawValue)
                        .tag(result.id)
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
                        LoaderView(.inline(.textAlt))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Metrics.Cell.verticalPadding.rawValue)
                    }
                }
            }
        }
        #if os(macOS)
        .focusedSelection($isListFocused, selection: $selection) {
            results.first?.id
        }
        .onKeyPress(.return) {
            guard let selection else { return .ignored }
            activation = Activation(resultID: selection)
            return .handled
        }
        #endif
        .disabled(isResolvingPage)
        .overlay {
            if isLoading && results.isEmpty {
                LoaderView(.pagination)
            } else if !isLoading && results.isEmpty {
                ContentUnavailableView {
                    Label(S(.clientsSectionNoresults(query)), image: .magnifyingglass)
                }
            }
        }
        .overlay {
            if isResolvingPage {
                LoaderView(.hud)
            }
        }
        .task(id: loadKey) {
            pages = []
            isLoading = false
            loadNextPage()
        }
        .alert($alert)
    }

    // MARK: Actions
    private func openButton(for result: any SearchResult) -> some View {
        Button {
            Task {
                isResolvingPage = !result.pageURLAvailable
                defer { isResolvingPage = false }
                do throws(AppError) {
                    openURL(try await result.pageURL())
                }
                catch {
                    alert = Alert(title: error.localizedDescription)
                }
            }
        } label: {
            Label(S(.actionOpen), image: .macwindow)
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
        Task {
            do throws(AppError) {
                let items = try await key.api.getResults(query: key.query, page: page)
                // ignore a response for a query, a site or a page that's no longer current
                guard key == loadKey, page == pages.count else { return }

                isLoading = false
                pages.append(items)
                if page == 0 {
                    Preferences.shared.addHistory(key.query)
                }
            }
            catch {
                guard key == loadKey, page == pages.count else { return }

                isLoading = false
                alert = Alert(title: S(.errorTitleCannotLoadResults), error: error)
            }
        }
    }
}
