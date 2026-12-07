//
//  Strings+Localized.swift
//  Magneto
//
//  Created by syan on 30/05/2024.
//  Copyright © 2024 Syan.
//

import Foundation

func S(_ key: LocalizedStringResource) -> String {
    return String(localized: key)
}

enum Quantity {
    case torrentRemoved
    
    fileprivate func parts(count: Int) -> (zero: LocalizedStringResource, one: LocalizedStringResource, other: LocalizedStringResource) {
        switch self {
        case .torrentRemoved:
            return (zero: .torrentRemovedZero, one: .torrentRemovedOne, other: LocalizedStringResource.torrentRemovedOther(Int32(count)))
        }
    }
}

func S(_ quantity: Quantity, _ count: Int) -> String {
    let resource: LocalizedStringResource = switch count {
    case 0: quantity.parts(count: count).zero
    case 1: quantity.parts(count: count).one
    default: quantity.parts(count: count).other
    }
    return String(localized: resource)
}
