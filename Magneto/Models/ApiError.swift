//
//  ApiError.swift
//  Magneto
//
//  Created by syan on 15/02/2024.
//

import Foundation

struct ApiError: Decodable {
    let message: String
    let details: String?
}
