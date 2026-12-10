//
//  ClientFormCell.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import SwiftUI

struct ClientFormCell: View {
    let field: Client.FormField
    let binding: Binding<String>
    
    var body: some View {
        LabeledContent {
            Group {
                if field.isSecure {
                    SecureField(field.name, text: binding, prompt: Text(field.placeholder))
                }
                else {
                    TextField(field.name, text: binding, prompt: Text(field.placeholder))
                }
            }
            .labelsHidden()
            .textFieldStyle(.plain)
            .multilineTextAlignment(.trailing)
            #if os(iOS)
            .keyboardType(field.keyboardType)
            .textInputAutocapitalization(field == .name || field == .label ? .sentences : .never)
            #endif
            .textContentType(field.textContentType)
            .autocorrectionDisabled()
        } label: {
            Label {
                Text(field.name)
            } icon: {
                IconView(field.image, color: .accent, size: 20)
            }
        }
    }
}
