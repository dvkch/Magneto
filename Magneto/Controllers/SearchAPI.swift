//
//  SearchAPI.swift
//  Magneto
//
//  Created by syan on 15/02/2024.
//

import Foundation
import Alamofire

@MainActor
final class SearchAPI {

    static let shared = SearchAPI()

    nonisolated(unsafe) static var webUserAgent: String?

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 60
        configuration.timeoutIntervalForResource = 60
        // ignore cache for update management
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.urlCache = nil
        configuration.httpCookieStorage = .shared

        // once a WebKit challenge passed, send WebKit's User-Agent so Cloudflare accepts the clearance cookie
        let adapter = Adapter { request, _, completion in
            var request = request
            if let userAgent = SearchAPI.webUserAgent {
                request.headers.update(.userAgent(userAgent))
            }
            completion(.success(request))
        }
        session = Alamofire.Session(configuration: configuration, interceptor: adapter)
    }

    // MARK: Properties
    private let session: Session

    // MARK: Generic
    enum ScrapSource: Sendable {
        case url, content, loadedContent(String)
    }

    private func scrap<T: Decodable>(_ url: URL, using scrapper: String, source: ScrapSource = .url, into type: T.Type) async throws(AppError) -> T {
        var source = source
        if case .content = source {
            source = .loadedContent(try await loadPageContent(url))
        }

        var method = HTTPMethod.get
        var params = [String: String]()
        params["url"] = url.absoluteString

        if case let .loadedContent(body) = source {
            method = .post
            params["content"] = body
        }

        Log.i(.searchAPI, "LOADING: \(url)")
        return try await session
            .fetch(url: "https://hapier.syan.me/api/scrappers/\(scrapper)", method: method, params: params)
            .decoded(T.self)
    }

    // MARK: Mirror types
    private struct Mirror: Codable {
        let url: URL
    }
    private struct ValidationResponse: Codable {
        let value: String
    }
    struct MirrorConfig: Sendable {
        let listURL: URL
        let listScrapper: String
        let validatorScrapper: String
        let expectedValue: String
    }

    // MARK: Mirrors
    private var mirrorURLs = [URL: [URL]]()

    private func getWebMirrorURLs(config: MirrorConfig) async throws(AppError) -> [URL] {
        let urls = try await scrap(config.listURL, using: config.listScrapper, into: [Mirror].self).map(\.url)
        mirrorURLs[config.listURL] = urls
        return urls
    }

    private func isMirrorReachable(_ url: URL, config: MirrorConfig) async throws(AppError) -> URL {
        let response = try await scrap(url, using: config.validatorScrapper, into: ValidationResponse.self)
        guard response.value.contains(config.expectedValue) else {
            throw .noAvailableAPI
        }
        return url
    }

    func getWebMirrorURL(config: MirrorConfig, allowRetry: Bool = true) async throws(AppError) -> URL {
        guard let firstMirror = mirrorURLs[config.listURL]?.first else {
            guard allowRetry else {
                throw .noAvailableAPI
            }
            _ = try await getWebMirrorURLs(config: config)
            return try await getWebMirrorURL(config: config, allowRetry: false)
        }

        do throws(AppError) {
            return try await isMirrorReachable(firstMirror, config: config)
        }
        catch {
            mirrorURLs[config.listURL]?.remove(firstMirror)
            return try await getWebMirrorURL(config: config, allowRetry: allowRetry)
        }
    }

    // MARK: Results
    func getResults<T: SearchResult>(
        config: MirrorConfig,
        search: String, pathTemplate: [String?], queryItems: [URLQueryItem]?,
        scrapper: String, type: T.Type
    ) async throws(AppError) -> [T]
    {
        let mirror = try await getWebMirrorURL(config: config)
        return try await getResults(mirror: mirror, search: search, pathTemplate: pathTemplate, queryItems: queryItems, scrapper: scrapper, type: type)
    }

    func getResults<T: SearchResult>(
        mirror: URL, source: ScrapSource = .url,
        search: String, pathTemplate: [String?], queryItems: [URLQueryItem]?,
        scrapper: String, type: T.Type
    ) async throws(AppError) -> [T]
    {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        var url = mirror
        pathTemplate.forEach { part in
            url = url.appendingPathComponent(part ?? q)
        }
        if let queryItems {
            var components = URLComponents(url: url, resolvingAgainstBaseURL: true)
            components?.queryItems = queryItems
            url = components?.url ?? url
        }

        return try await scrap(url, using: scrapper, source: source, into: [T].self)
    }

    // MARK: Magnets
    private struct ResultPage: Codable {
        let url: URL
        let torrent: String?
    }

    func getTorrent(for url: URL, source: ScrapSource = .url, scrapper: String) async throws(AppError) -> Torrent {
        let result = try await scrap(url, using: scrapper, source: source, into: ResultPage.self)
        if let torrent = result.torrent {
            return .base64(result.url, torrent)
        }
        return .url(result.url)
    }

    // MARK: Variants
    private var variantsCache: [URL: [any SearchResultVariant]] = [:]

    func cachedVariants<T: SearchResultVariant>(for url: URL, type: T.Type) -> [T]? {
        return variantsCache[url] as? [T]
    }

    func loadVariants<T: SearchResultVariant>(for url: URL, source: ScrapSource = .url, scrapper: String, type: T.Type) async throws(AppError) {
        guard variantsCache[url] == nil else { return }
        variantsCache[url] = try await scrap(url, using: scrapper, source: source, into: [T].self)
    }

    // MARK: Page content
    private func loadPageContent(_ url: URL) async throws(AppError) -> String {
        do throws(AppError) {
            let data = try await session.fetch(url: url).data
            return String(decoding: data, as: UTF8.self)
        }
        catch {
            if case .request(let response) = error, response.response?.statusCode == 403, response.response?.value(forHTTPHeaderField: "Server") == "cloudflare" {
                return try await ChallengeCenter.solve(url: url)
            }
            throw error
        }
    }
}
