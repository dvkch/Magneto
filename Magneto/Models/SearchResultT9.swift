//
//  SearchResultT9.swift
//  Magneto
//
//  Created by syan on 24/01/2024.
//

import Foundation

struct SearchResultT9 : SearchResult, SearchResultVariant {

    // MARK: Properties
    let id: UUID
    let name: String
    let size: String?
    let seeders: Int?
    let leechers: Int?
    let verified: Bool = false
    let addedString: String?
    let addedDate: Date?
    private let pagePath: String

    // MARK: Decodable
    private enum CodingKeys: String, CodingKey {
        case name = "name"
        case size = "size"
        case seeders = "seeders"
        case leechers = "leechers"
        case addedString = "added"
        case addedDate = "added_parsed"
        case pagePath = "url"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id          = UUID()
        name        = try container.decode(String.self, forKey: .name)
        size        = try container.decodeIfPresent(String.self, forKey: .size)
        seeders     = (try container.decodeIfPresent(IntMaybeString.self, forKey: .seeders))?.value
        leechers    = (try container.decodeIfPresent(IntMaybeString.self, forKey: .leechers))?.value
        addedString = try container.decodeIfPresent(String.self, forKey: .addedString)
        addedDate   = try container.decodeIfPresent(Date.self, forKey: .addedDate)
        pagePath    = try container.decode(String.self, forKey: .pagePath)
    }

    // MARK: URLs
    let pageURLAvailable: Bool = false

    func pageURL() async throws(AppError) -> URL {
        return SearchAPIT9.shared.getWebMirrorURL().appendingPathComponent(pagePath)
    }

    func torrent() async throws(AppError) -> Torrent {
        return try await SearchAPIT9.shared.getMagnet(result: self)
    }

    // MARK: Variants
    func loadVariants() async throws(AppError) {}

    var variants: [SearchResultVariant]? {
        return [self]
    }

    // MARK: Description
    var description: String {
        return "SearchResultT9: \(name), \(size ?? "<no size>")"
    }
}
