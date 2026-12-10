//
//  TransmissionAPI.swift
//  Magneto
//
//  Created by syan on 03/12/2018.
//

import Foundation
import BrightFutures
import Alamofire

// https://trac.transmissionbt.com/browser/trunk/extras/rpc-spec.txt
// https://github.com/transmission/transmission/blob/1.70/doc/rpc-spec.txt
@MainActor
final class TransmissionAPI {

    // MARK: Init
    static let shared = TransmissionAPI()

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 10
        configuration.timeoutIntervalForResource = 10
        session = Alamofire.Session(configuration: configuration, interceptor: self)
    }

    // MARK: Properties
    private var session: Session!
    private var pendingAuthentications = [String: [(RetryResult) -> Void]]()
    private var declinedAuthenticationRequests = Set<UUID>()
    private var transmissionSessionIDs = [String: String]()

    // MARK: Types
    private struct TransmissionResponse: Decodable {
        struct Item : Decodable {
            let id: Int
            let doneDate: Int
            let name: String
        }

        let result: String
        let items: [Item]

        private enum CodingKeys: String, CodingKey {
            case result = "result", arguments = "arguments"
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            result = try container.decode(String.self, forKey: .result)

            if let arguments = try? container.decode([String: [Item]].self, forKey: .arguments) {
                items = arguments["torrents"] ?? []
            }
            else {
                items = []
            }
        }
    }

    // MARK: API
    func addTorrent(_ torrent: Torrent, to client: Client) -> Future<String?, AppError> {
        var arguments: Parameters = [:]
        arguments["labels"] = [client.label].removingNils()

        switch torrent {
        case .url(let url):             arguments["filename"] = url.absoluteString
        case .base64(_, let base64):    arguments["metainfo"] = base64
        }

        let parameters: Parameters = [
            "method":"torrent-add",
            "arguments": arguments
        ]

        return session
            .request(url: client.apiURL, method: HTTPMethod.post, params: parameters, encoding: JSONEncoding(), headers: nil)
            .codable(type: TransmissionResponse.self)
            .map { $0.result }
    }

    func removeCompletedTorrents(in client: Client) -> Future<Int, AppError> {
        return self
            .listEndedTorrents(for: client)
            .flatMap { ids in self.removeTorrents(ids: ids, from: client) }
    }

    private func listEndedTorrents(for client: Client) -> Future<[Int], AppError> {
        let parameters: Parameters = [
            "method":"torrent-get",
            "arguments": ["fields": ["id", "doneDate", "name"]]
        ]

        return session
            .request(url: client.apiURL, method: HTTPMethod.post, params: parameters, encoding: JSONEncoding(), headers: nil)
            .codable(type: TransmissionResponse.self)
            .map { response in response.items.filter { $0.doneDate > 0 }.map { $0.id } }
    }

    private func removeTorrents(ids: [Int], from client: Client) -> Future<Int, AppError> {
        guard !ids.isEmpty else { return Future<Int, AppError>(value: 0) }

        let parameters: Parameters = [
            "method":"torrent-remove",
            "arguments": [
                "ids": ids,
                "delete-local-data": false
            ] as Parameters
        ]

        return session
            .request(url: client.apiURL, method: HTTPMethod.post, params: parameters, encoding: JSONEncoding(), headers: nil)
            .codable(type: TransmissionResponse.self)
            .map { _ in ids.count }
    }
}

extension TransmissionAPI: RequestInterceptor {

    nonisolated func adapt(_ urlRequest: URLRequest, for session: Session, completion: @escaping @Sendable (Result<URLRequest, any Error>) -> Void) {
        Task { @MainActor in
            completion(.success(self.authenticated(urlRequest)))
        }
    }

    nonisolated func retry(_ request: Request, for session: Session, dueTo error: any Error, completion: @escaping @Sendable (RetryResult) -> Void) {
        Task { @MainActor in
            self.handleRetry(of: request, completion: completion)
        }
    }

    private func authenticated(_ urlRequest: URLRequest) -> URLRequest {
        guard let client = urlRequest.client else { return urlRequest }

        var request = urlRequest
        if let u = client.username, let p = client.password, let base64 = "\(u):\(p)".data(using: .utf8)?.base64EncodedString() {
            request.setValue("Basic " + base64, forHTTPHeaderField: "Authorization")
        }
        if let sessionID = transmissionSessionIDs[client.id] {
            request.setValue(sessionID, forHTTPHeaderField: "X-Transmission-Session-Id")
        }
        return request
    }

    private func handleRetry(of request: Request, completion: @escaping @Sendable (RetryResult) -> Void) {
        // the user already declined to authenticate this request: Alamofire asks again when its response handler fails
        if declinedAuthenticationRequests.remove(request.id) != nil {
            completion(.doNotRetry)
            return
        }

        guard let client = request.request?.client, request.retryCount < 5 else {
            completion(.doNotRetry)
            return
        }

        if request.response?.statusCode == 409,
            let sessionID = request.response?.allHeaderFields["X-Transmission-Session-Id"] as? String
        {
            transmissionSessionIDs[client.id] = sessionID
            completion(.retryWithDelay(0.1))
            return
        }

        if request.response?.statusCode == 401 {
            let pendingCompletion: (RetryResult) -> Void = { result in
                if case .doNotRetry = result {
                    self.declinedAuthenticationRequests.insert(request.id)
                }
                completion(result)
            }

            if pendingAuthentications.keys.contains(client.id) {
                pendingAuthentications[client.id]?.append(pendingCompletion)
                return
            }
            pendingAuthentications[client.id] = [pendingCompletion]

            AuthenticationCenter.shared.prompt(for: client) { cancelled in
                let completions = self.pendingAuthentications[client.id] ?? []
                self.pendingAuthentications.removeValue(forKey: client.id)

                if cancelled {
                    completions.forEach { $0(.doNotRetry) }
                }
                else {
                    completions.forEach { $0(.retryWithDelay(0.1)) }
                }
            }
            return
        }

        completion(.doNotRetry)
    }
}
