//
//  AuthenticationCenter.swift
//  Magneto
//
//  Created by syan on 09/12/2026.
//

import SwiftUI

@MainActor
@Observable
final class AuthenticationCenter {
    static let shared = AuthenticationCenter()

    var client: Client?
    var username = ""
    var password = ""
    private var completion: ((_ cancelled: Bool) -> Void)?

    nonisolated static func prompt(for client: Client, completion: @escaping (_ cancelled: Bool) -> Void) {
        Task { @MainActor in
            shared.show(for: client, completion: completion)
        }
    }

    private func show(for client: Client, completion: @escaping (_ cancelled: Bool) -> Void) {
        guard self.client == nil else {
            completion(true)
            return
        }
        self.client = client
        self.username = client.username ?? ""
        self.password = ""
        self.completion = completion
    }

    func login() {
        guard var client else { return }
        client.username = username
        client.password = password
        Preferences.shared.addClient(client)
        finish(cancelled: false)
    }

    func cancel() {
        finish(cancelled: true)
    }

    private func finish(cancelled: Bool) {
        let completion = self.completion
        self.client = nil
        self.completion = nil
        completion?(cancelled)
    }
}
