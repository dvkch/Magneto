//
//  SearchAPIT9.swift
//  Magneto
//
//  Created by syan on 24/01/2024.
//

import Foundation

struct SearchAPIT9 {

    // MARK: Init
    static let shared = SearchAPIT9()
    private init() {}

    // MARK: Properties
    // mirror list for next time: https://www.creativepixelmag.com/torrent9/
    private let apiURL = URL(string: "https://www.torrent9.bid/")!

    // MARK: Methods
    func getWebMirrorURL() -> URL {
        return apiURL
    }

    func getResults(query: String, page: Int) async throws(AppError) -> [SearchResultT9] {
        return try await SearchAPI.shared.getResults(
            mirror: apiURL,
            search: query,
            pathTemplate: ["recherche", nil, "\(page * 50 + 1)"],
            queryItems: nil,
            scrapper: "t9_results",
            type: SearchResultT9.self
        )
    }

    func getMagnet(result: SearchResultT9) async throws(AppError) -> Torrent {
        let pageURL = try await result.pageURL()
        return try await SearchAPI.shared.getTorrent(for: pageURL, scrapper: "t9_magnet")
    }
}
