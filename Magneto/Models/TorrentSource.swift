//
//  TorrentSource.swift
//  Magneto
//
//  Created by syan on 09/12/2026.
//

import Foundation

enum TorrentSource: Identifiable {
    case resolved(Torrent)
    case result(any SearchResult, any SearchResultVariant)

    var id: String {
        name ?? ""
    }

    var name: String? {
        switch self {
        case .resolved(let torrent):
            return torrent.name
        case .result(let result, let variant):
            if result.name == variant.name {
                return variant.name
            }
            return "\(result.name) (\(variant.name))"
        }
    }

    func get() async throws(AppError) -> Torrent {
        switch self {
        case .resolved(let torrent):
            return torrent
        case .result(_, let variant):
            return try await variant.torrent()
        }
    }
}
