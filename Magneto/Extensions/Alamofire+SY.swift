//
//  Alamofire+SY.swift
//  Magneto
//
//  Created by syan on 29/11/2018.
//

import Alamofire
import BrightFutures
import Foundation

extension URLRequest {
    @MainActor
    var client: Client? {
        guard let requestURL = self.url else { return nil }
        for client in Preferences.shared.clients {
            if requestURL.absoluteString.hasPrefix(client.apiURL.absoluteString) {
                return client
            }
            if requestURL.absoluteString.hasPrefix(client.webURL.absoluteString) {
                return client
            }
        }
        return nil
    }
}

struct AlamofireDataResponse: CustomDebugStringConvertible, Sendable {
    let data: Data
    let error: AFError?
    let request: URLRequest?
    let response: HTTPURLResponse?

    var debugDescription: String {
        var parts = [String]()
        if let request {
            parts.append("Request:")
            parts.append("- method: \(request.httpMethod ?? "")")
            parts.append("- url: \(request.url?.absoluteString ?? "")")
            parts.append("- headers:")
            for (k, v) in request.allHTTPHeaderFields ?? [:] {
                parts.append("    \(k): \(v)")
            }
            if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
                parts.append("- body: \(bodyString)")
            }
        }
        if let response {
            parts.append("Response:")
            parts.append("- status: \(response.statusCode)")
            parts.append("- headers:")
            for (k, v) in response.allHeaderFields {
                parts.append("    \(k): \(v)")
            }
            parts.append(String(data: data, encoding: .utf8) ?? "")
        }
        return parts.joined(separator: "\n")
    }

    func decoded<T: Decodable>(_ type: T.Type) throws(AppError) -> T {
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .formatted(.isoFormatter)
            return try decoder.decode(T.self, from: data)
        }
        catch {
            Log.e(.searchAPI, "Error decoding response: \(error)")
            Log.e(.searchAPI, debugDescription)
            Log.e(.searchAPI, "-----------------")
            throw .decoding(String(describing: T.self), error.localizedDescription)
        }
    }
}

extension Session {
    func fetch(
        url: URLConvertible, method: HTTPMethod = .get,
        params: Parameters? = nil, encoding: any ParameterEncoding = URLEncoding.default,
        headers: HTTPHeaders? = nil
    ) async throws(AppError) -> AlamofireDataResponse {
        let response = await request(url, method: method, parameters: params, encoding: encoding, headers: headers)
            .validate()
            .serializingData(automaticallyCancelling: true)
            .response

        let r = AlamofireDataResponse(
            data: response.data ?? Data(),
            error: response.error,
            request: response.request,
            response: response.response
        )
        switch response.result {
        case .success:
            return r
        case .failure:
            throw .request(r)
        }
    }

    // TODO: remove once the search side is converted to async
    func request(
        url: URLConvertible, method: HTTPMethod = .get,
        params: Parameters? = nil, encoding: ParameterEncoding = URLEncoding.default,
        headers: HTTPHeaders? = nil
    ) -> Future<AlamofireDataResponse, AppError> {
        return Future<AlamofireDataResponse, AppError> { resolver in
            self.request(url, method: method, parameters: params, encoding: encoding, headers: headers)
                .validate()
                .responseData(queue: .main) { response in
                    let r = AlamofireDataResponse(
                        data: response.data ?? Data(),
                        error: response.error,
                        request: response.request,
                        response: response.response
                    )
                    switch response.result {
                    case .success:
                        resolver(.success(r))
                    case .failure:
                        resolver(.failure(AppError.request(r)))
                    }
                }
        }
    }
}

// TODO: remove once the search side is converted to async
extension Future where T == AlamofireDataResponse, E == AppError {
    func data() -> Future<Data, E> {
        return map { $0.data }
    }

    func codable<U: Decodable>(type: U.Type) -> Future<U, E> {
        return flatMap { response -> Result<U, E> in
            do throws(AppError) {
                return .success(try response.decoded(U.self))
            }
            catch {
                return .failure(error)
            }
        }
    }
}
