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

    private var suggestions: [String] {
        isSearching ? preferences.prevSearches(matching: query) : []
    }

    var body: some View {
        ClientsView()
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
                NavigationBar(title: "Magneto", buttons: {
                    WebsiteMenu()
                }, bottomView: {
                    SearchField(text: $query, isFocused: $isSearching, onSubmit: submit) }
                )
            }
            .navigationDestination(item: $submittedQuery) { query in
                ResultsView(query: query)
            }
            .backgroundStyle(.back)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func submit(_ value: String) {
        let value = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        query = value
        submittedQuery = value
    }
}
