//
//  SearchAPIKind.swift
//  Magneto
//
//  Created by syan on 22/06/2023.
//  Copyright © 2023 Syan.
//

import SwiftUI
import BrightFutures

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
    func getResults(query: String, page: Int) -> Future<[any SearchResult], AppError> {
        switch self {
        case .tpb:   return SearchAPITpb.shared.getResults(query: query, page: page).map { $0 as [any SearchResult] }
        case .leetx: return SearchAPILeetx.shared.getResults(query: query, page: page).map { $0 as [any SearchResult] }
        case .t9:    return SearchAPIT9.shared.getResults(query: query, page: page).map { $0 as [any SearchResult] }
        case .yts:   return SearchAPIYts.shared.getResults(query: query, page: page).map { $0 as [any SearchResult] }
        }
    }
}
