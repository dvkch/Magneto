//
//  SearchAPILeetx.swift
//  Magneto
//
//  Created by syan on 22/06/2023.
//

import Foundation

struct SearchAPILeetx {

    // MARK: Init
    static let shared = SearchAPILeetx()
    private init() {}

    // MARK: Properties
    let apiURL = URL(string: "https://1337x.to")!

    // MARK: Methods
    func getResults(query: String, page: Int) async throws(AppError) -> [SearchResultLeetx] {
        return try await SearchAPI.shared.getResults(
            mirror: apiURL,
            source: .content, // Hapier is somewhat able to circumvent potential CF protections, but it still is faster to do on-device
            search: query.replacingOccurrences(of: " ", with: " "),
            pathTemplate: ["search", nil, String(1 + page), ""], // needs to end with a /
            queryItems: nil,
            scrapper: "1337x_results",
            type: SearchResultLeetx.self
        )
    }

    func getMagnet(pageURL: URL) async throws(AppError) -> Torrent {
        return try await SearchAPI.shared.getTorrent(for: pageURL, source: .content, scrapper: "1337x_magnet")
    }
}
