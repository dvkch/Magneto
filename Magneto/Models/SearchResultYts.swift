//
//  SearchResultYts.swift
//  Magneto
//
//  Created by syan on 13/02/2024.
//

import Foundation

struct SearchResultYts : SearchResult {

    // MARK: Properties
    let id: UUID
    let name: String
    let verified: Bool = true
    let addedString: String? = nil
    let addedDate: Date? = nil
    let resultPageURL: URL

    // MARK: Decodable
    private enum CodingKeys: String, CodingKey {
        case name = "name"
        case resultPageURL = "url"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id              = UUID()
        name            = try container.decode(String.self, forKey: .name)
        resultPageURL   = try container.decode(URL.self, forKey: .resultPageURL)
    }

    // MARK: URLs
    let pageURLAvailable: Bool = true

    func pageURL() async throws(AppError) -> URL {
        return resultPageURL
    }

    // MARK: Variants
    func loadVariants() async throws(AppError) {
        try await SearchAPIYts.shared.loadVariants(for: self)
    }

    @MainActor
    var variants: [any SearchResultVariant]? {
        return SearchAPIYts.shared.cachedVariants(for: self) as [any SearchResultVariant]?
    }

    // MARK: Description
    var description: String {
        return "SearchResultYts: \(name)"
    }
}

struct SearchResultVariantYts : SearchResultVariant, Decodable {

    // MARK: Properties
    let name: String
    let size: String?

    let seeders: Int? = nil
    let leechers: Int? = nil

    let torrentBase64: String?
    let downloadURL: URL

    // MARK: Decodable
    private enum CodingKeys: String, CodingKey {
        case name = "name"
        case downloadURL = "url"
        case torrentBase64 = "torrent"
        case size = "size"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name          = try container.decode(String.self, forKey: .name)
        downloadURL   = try container.decode(URL.self, forKey: .downloadURL)
        torrentBase64 = try container.decodeIfPresent(String.self, forKey: .torrentBase64)
        size          = try container.decodeIfPresent(String.self, forKey: .size)
    }

    // MARK: URLs
    func torrent() async throws(AppError) -> Torrent {
        if let torrentBase64 {
            return .base64(downloadURL, torrentBase64)
        }
        return .url(downloadURL)
    }

    // MARK: Description
    var description: String {
        return "SearchResultVariantYts: \(name), \(downloadURL)"
    }
}
