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
        .toolbar(.hidden, for: .navigationBar)
        .safeAreaInset(edge: .top, spacing: 0) {
            NavigationBar(title: Bundle.main.localizedName ?? "", buttons: {
                WebsiteMenu()
            }, bottomView: {
                SearchField(text: $query, isFocused: $isSearching, onSubmit: submit)
            })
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
        .onChange(of: query) { _, newValue in
            if newValue.isEmpty {
                submittedQuery = nil
            }
        }
        .backgroundStyle(.back)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func submit(_ value: String) {
        let value = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        query = value
        submittedQuery = value
        isSearching = false
    }
}
