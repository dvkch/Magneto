//
//  AppAPI.swift
//  Magneto
//
//  Created by syan on 22/06/2023.
//

import Foundation
import Alamofire

final class AppAPI: Sendable {

    // MARK: Init
    static let shared = AppAPI()

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 20
        // ignore cache for update management
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        session = Alamofire.Session(configuration: configuration)
    }

    // MARK: Properties
    private let session: Session

    // MARK: Update
    static var updateURL: URL {
        #if targetEnvironment(macCatalyst)
        return URL(string: "https://github.com/dvkch/Magneto/releases/latest/")!
        #else
        return URL(string: "https://ota.syan.me/")!
        #endif
    }

    private struct BundleInfoPlist: Decodable {
        let version: IntMaybeString
        private enum CodingKeys: String, CodingKey {
            case version = "CFBundleVersion"
        }
    }

    private func getLatestBuildNumber() async throws(AppError) -> Int {
        let data = try await session.fetch(url: "https://ota.syan.me/apps/Magneto.plist").data
        guard let onlinePlist = try? PropertyListDecoder().decode(BundleInfoPlist.self, from: data) else {
            throw .noAvailableAPI
        }
        return onlinePlist.version.value
    }

    func isUpdateAvailable() async -> Bool {
        do {
            let currentBuild = Int(Bundle.main.buildVersion) ?? 0
            return try await getLatestBuildNumber() > currentBuild
        }
        catch {
            Log.e(.update, "Couldn't download dist plist: \(error)")
            return false
        }
    }
}
