//
//  BrightFutures+SY.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import Foundation
import BrightFutures

extension Future {
    func async() async throws(Value.Error) -> Value.Value {
        try await withCheckedThrowingContinuation { continuation in
            self.onComplete { continuation.resume(with: $0) }
        }
    }
}
