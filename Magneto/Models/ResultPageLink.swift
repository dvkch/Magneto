//
//  ResultPageLink.swift
//  Magneto
//
//  Created by syan on 09/12/2026.
//

import SwiftUI
import CoreTransferable
import UniformTypeIdentifiers

struct ResultPageLink: Transferable {
    let result: any SearchResult

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .url) { link in
            Data(try await link.result.pageURL().async().absoluteString.utf8)
        }
    }
}
