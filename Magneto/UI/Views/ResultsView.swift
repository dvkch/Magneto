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

    @State private var preferences = Preferences.shared
    @State private var results: [any SearchResult] = []
    @State private var isLoading = false
    @State private var error: AppError?

    var body: some View {
        List {
            ForEach(results, id: \.id) { result in
                ResultCell(result: result, query: query) { variant in
                    // TODO: open the torrent popup for this variant
                } encounteredError: { error in
                    self.error = error
                }
            }
        }
        .overlay {
            if isLoading && results.isEmpty {
                ProgressView()
            }
        }
        .task(id: query) {
            guard results.isEmpty else { return }
            load()
        }
        .onChange(of: preferences.searchAPI) { _, _ in
            load()
        }
        .alert(
            S(.errorTitleCannotLoadResults),
            isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })
        ) {
            Button(S(.actionClose), role: .cancel) {}
        } message: {
            Text(verbatim: error?.localizedDescription ?? "")
        }
    }

    private func load() {
        isLoading = true
        Preferences.shared.searchAPI.getResults(query: query, page: 0).onComplete { result in
            isLoading = false
            switch result {
            case .success(let items):
                results = items
                Preferences.shared.addHistory(query)
            case .failure(let error):
                self.error = error
            }
        }
    }
}
