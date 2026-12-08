//
//  Alamofire+SY.swift
//  Magneto
//
//  Created by syan on 07/12/2026.
//

import SwiftUI

extension AttributedString {
    func highlighting(_ words: [String], with color: Color) -> AttributedString {
        var result = self
        for word in words {
            var searchStart = result.startIndex
            while let range = result[searchStart...].range(of: word, options: [.caseInsensitive, .diacriticInsensitive]) {
                result[range].foregroundColor = color
                searchStart = range.upperBound
            }
        }
        return result
    }
}
