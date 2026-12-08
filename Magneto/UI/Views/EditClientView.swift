//
//  EditClientView.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//


import SwiftUI

struct EditClientView: View {
    let client: Client

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                LabeledContent(S(.clientNamePlaceholder), value: client.name)
                LabeledContent(S(.clientHostPlaceholder), value: client.host)
                LabeledContent(S(.clientPortPlaceholder), value: String(client.portOrDefault))
            }
            .navigationTitle(Text(verbatim: client.name))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(S(.actionClose)) {
                        dismiss()
                    }
                }
            }
        }
    }
}
