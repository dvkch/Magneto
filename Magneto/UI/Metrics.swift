//
//  Metrics.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI

struct Metrics {
    enum Search: CGFloat {
        case horizontalPadding = 14
        case iconSpacing = 8
        case iconSize = 16
    }
    
    enum Cell: CGFloat {
        #if os(macOS)
        case verticalPadding = 8
        #else
        case verticalPadding = 0
        #endif
    }
}

func platformValue<T>(iOS: T, macOS: T) -> T {
    #if os(macOS)
    return macOS
    #else
    return iOS
    #endif
}
