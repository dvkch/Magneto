//
//  SearchAPIKind.swift
//  Magneto
//
//  Created by syan on 22/06/2023.
//

import SwiftUI

enum SearchAPIKind: String, Codable, Equatable, CaseIterable {
    case tpb = "tpb"
    case leetx = "leetx"
    case t9 = "t9"
    case yts = "yts"

    var title: String {
        switch self {
        case .tpb:      return "The Pirate Bay"
        case .leetx:    return "1337x"
        case .t9:       return "Torrent9"
        case .yts:      return "YTS"
        }
    }

    var icon: ImageResource {
        switch self {
        case .tpb:      return .sailboat
        case .leetx:    return .cloud
        case .t9:       return ._9AltSquare
        case .yts:      return .film
        }
    }
}

extension SearchAPIKind {
    func getResults(query: String, page: Int) async throws(AppError) -> [any SearchResult] {
        switch self {
        case .tpb:   return try await SearchAPITpb.shared.getResults(query: query, page: page)
        case .leetx: return try await SearchAPILeetx.shared.getResults(query: query, page: page)
        case .t9:    return try await SearchAPIT9.shared.getResults(query: query, page: page)
        case .yts:   return try await SearchAPIYts.shared.getResults(query: query, page: page)
        }
    }
}
