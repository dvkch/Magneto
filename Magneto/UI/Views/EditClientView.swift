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

    @State private var draft: Client
    @State private var showsErrors = false
    @Environment(\.dismiss) private var dismiss

    private let serverFields: [Client.FormField] = [.name, .host, .port, .label]
    private let authenticationFields: [Client.FormField] = [.username, .password]

    init(client: Client) {
        self.client = client
        self._draft = State(initialValue: client)
    }

    private var isCreation: Bool {
        Preferences.shared.clientWithIdentifier(client.id) == nil
    }

    private var hasChanges: Bool {
        draft != client
    }

    var body: some View {
        Form {
            section(for: serverFields)
            section(for: authenticationFields)
        }
        .navigationTitle(isCreation ? S(.clientTitleNew) : S(.clientTitleEdit))
        .navigationBarTitleDisplayMode(.inline)
        .accentNavigationBar()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(S(.actionCancel)) {
                    dismiss()
                }
                .tint(.textOnAccent)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(S(.actionSave)) {
                    save()
                }
                .tint(.textOnAccent)
            }
        }
        .interactiveDismissDisabled(hasChanges)
    }

    // MARK: Sections
    private func section(for fields: [Client.FormField]) -> some View {
        Section {
            ForEach(fields, id: \.self) { field in
                ClientFormCell(field: field, binding: binding(for: field))
            }
        } footer: {
            let messages = fields.compactMap { field in
                draft.formErrors[field]?.message(for: field)
            }
            if showsErrors, !messages.isEmpty {
                Text(verbatim: messages.joined(separator: "\n"))
                    .foregroundStyle(.leecher)
            }
        }
    }

    // MARK: Bindings
    private func binding(for field: Client.FormField) -> Binding<String> {
        switch field {
        case .name:
            return $draft.name
        case .host:
            return $draft.host
        case .port:
            return Binding(get: { draft.port.map(String.init) ?? "" }, set: { draft.port = Int($0) })
        case .label:
            return Binding(get: { draft.label ?? "" }, set: { draft.label = $0.nilIfEmpty })
        case .username:
            return Binding(get: { draft.username ?? "" }, set: { draft.username = $0.nilIfEmpty })
        case .password:
            return Binding(get: { draft.password ?? "" }, set: { draft.password = $0.nilIfEmpty })
        }
    }

    // MARK: Actions
    private func save() {
        guard draft.formErrors.isEmpty else {
            withAnimation {
                showsErrors = true
            }
            return
        }
        Preferences.shared.addClient(draft)
        dismiss()
    }
}
