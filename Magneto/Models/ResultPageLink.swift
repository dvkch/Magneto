//
//  ResultPageLink.swift
//  Magneto
//
//  Created by syan on 09/12/2026.
//

import SwiftUI
import CoreTransferable

struct ResultPageLink: Transferable {
    let result: any SearchResult

    static var transferRepresentation: some TransferRepresentation {
        ProxyRepresentation(exporting: { link in
            try await link.result.pageURL().async()
        })
    }
}
