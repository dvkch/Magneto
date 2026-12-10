//
//  SearchAPIYts.swift
//  Magneto
//
//  Created by syan on 13/02/2024.
//

import Foundation

struct SearchAPIYts {

    // MARK: Init
    static let shared = SearchAPIYts()
    private init() {}

    // MARK: Properties
    private let apiURL = URL(string: "https://yts.gg")!

    // MARK: Methods
    func getResults(query: String, page: Int) async throws(AppError) -> [SearchResultYts] {
        var queryItems = [URLQueryItem]()
        if page > 0 {
            queryItems.append(URLQueryItem(name: "page", value: String(1 + page)))
        }
        return try await SearchAPI.shared.getResults(
            mirror: apiURL,
            source: .content,
            search: query,
            pathTemplate: ["browse-movies", nil],
            queryItems: queryItems,
            scrapper: "yts_results",
            type: SearchResultYts.self
        )
    }

    @MainActor
    func cachedVariants(for result: SearchResultYts) -> [SearchResultVariantYts]? {
        return SearchAPI.shared.cachedVariants(for: result.resultPageURL, type: SearchResultVariantYts.self)
    }

    func loadVariants(for result: SearchResultYts) async throws(AppError) {
        try await SearchAPI.shared.loadVariants(
            for: result.resultPageURL, source: .content, scrapper: "yts_variants", type: SearchResultVariantYts.self
        )
    }
}
