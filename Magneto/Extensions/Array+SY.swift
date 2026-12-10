//
//  Array+SY.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import Foundation

extension Array where Element: Equatable {
    func element(movingFrom element: Element?, by offset: Int) -> Element? {
        guard !isEmpty else { return nil }
        guard let element, let index = firstIndex(of: element) else {
            return offset > 0 ? first : last
        }
        return self[Swift.min(Swift.max(index + offset, 0), count - 1)]
    }
}
