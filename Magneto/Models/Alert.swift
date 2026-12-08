//
//  Alert.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import Foundation

struct Alert: Identifiable {
    let id = UUID()
    let title: String
    var message: String? = nil
}
