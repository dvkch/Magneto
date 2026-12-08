//
//  ChallengeCenter.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI
import BrightFutures

@MainActor
@Observable
final class ChallengeCenter {
    static let shared = ChallengeCenter()
    var visible: Challenge?

    nonisolated static func solve(url: URL) -> Future<String, AppError> {
        let promise = Promise<String, AppError>()
        Task { @MainActor in
            let challenge = Challenge(url: url) { promise.complete($0) }

            // give the challenge a chance to pass on its own before showing it
            try? await Task.sleep(for: .seconds(3))
            if !challenge.isFinished {
                shared.visible = challenge
            }
        }
        return promise.future
    }
}
