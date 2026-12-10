//
//  URL+SY.swift
//  Magneto
//
//  Created by syan on 28/11/2018.
//

import Foundation

extension URL {
    var magnetName: String? {
        guard let components = URLComponents(url: self, resolvingAgainstBaseURL: false) else { return nil }
        guard let nameQuery = components.queryItems?.first(where: { $0.name == "dn" }) else { return nil }
        return nameQuery.value
    }
}

extension URL: @retroactive Identifiable {
    public var id: String { absoluteString }
}
