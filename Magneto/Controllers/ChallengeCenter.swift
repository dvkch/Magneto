//
//  ChallengeCenter.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI

@MainActor
@Observable
final class ChallengeCenter {
    static let shared = ChallengeCenter()
    var visible: Challenge?

    static func solve(url: URL) async throws(AppError) -> String {
        let result: Result<String, AppError> = await withCheckedContinuation { continuation in
            let challenge = Challenge(url: url) { result in
                continuation.resume(returning: result)
            }

            // give the challenge a chance to pass on its own before showing it
            Task {
                try? await Task.sleep(for: .seconds(3))
                if !challenge.isFinished {
                    shared.visible = challenge
                }
            }
        }
        return try result.get()
    }
}
