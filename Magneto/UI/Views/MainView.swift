//
//  MainView.swift
//  Magneto
//
//  Created by syan on 07/12/2026.
//

import SwiftUI

struct MainView: View {
    @State var preferences: Preferences = .shared
    @State private var query = ""
    @FocusState private var isSearching: Bool
    @State private var submittedQuery: String?
    @State private var downloadSource: TorrentSource?

    private var suggestions: [String] {
        isSearching ? preferences.prevSearches(matching: query) : []
    }

    var body: some View {
        ZStack {
            if let submittedQuery {
                ResultsView(query: submittedQuery) { source in
                    isSearching = false
                    downloadSource = source
                }
                .transition(.opacity)
            } else {
                ClientsView()
                    .transition(.opacity)
            }
        }
        .backgroundStyle(.back)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaPadding(.top, 16)
        .animation(.easeOut(duration: 0.2), value: submittedQuery)
        .overlay(alignment: .top) {
            ZStack(alignment: .top) {
                if !suggestions.isEmpty {
                    SuggestionsView(suggestions: suggestions, submit: submit, dismiss: {
                        isSearching = false
                    })
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.easeOut(duration: 0.3), value: suggestions)
        }
        #if os(macOS)
        .toolbar(removing: .title)
        .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
        #else
        .toolbar(.hidden, for: .navigationBar)
        #endif
        .safeAreaInset(edge: .top, spacing: 0) {
            NavigationBar(title: Bundle.main.localizedName ?? "", buttons: {
                WebsiteMenu()
            }, bottomView: {
                SearchField(text: $query, isFocused: $isSearching, onSubmit: submit)
                    #if os(macOS)
                    .task {
                        // the window has to become key before a field can take the focus
                        try? await Task.sleep(for: .milliseconds(200))
                        isSearching = true
                    }
                    #endif
            })
        }
        .onChange(of: query) { _, newValue in
            if newValue.isEmpty {
                submittedQuery = nil
            }
        }
        .overlay {
            ZStack {
                if let downloadSource {
                    DownloadPopup(source: downloadSource) {
                        self.downloadSource = nil
                    }
                    .transition(.opacity)
                }
            }
            .animation(.easeOut(duration: 0.2), value: downloadSource?.id)
        }
        .onOpenURL { url in
            if url.scheme == "magnet" {
                downloadSource = .resolved(.url(url))
            }
            else if url.isFileURL, url.pathExtension.lowercased() == "torrent" {
                let isAccessing = url.startAccessingSecurityScopedResource()
                defer {
                    if isAccessing {
                        url.stopAccessingSecurityScopedResource()
                    }
                }
                if let data = try? Data(contentsOf: url) {
                    downloadSource = .resolved(.base64(url, data.base64EncodedString()))
                }
            }
        }
    }

    private func submit(_ value: String) {
        let value = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        query = value
        submittedQuery = value
        isSearching = false
    }
}
