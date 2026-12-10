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
    
    @ScaledMetric private var iconSize: CGFloat = 20
    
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
            .multilineTextAlignment(.trailing)
            .keyboardType(field.keyboardType)
            .textContentType(field.textContentType)
            .textInputAutocapitalization(field == .name || field == .label ? .sentences : .never)
            .autocorrectionDisabled()
        } label: {
            Label {
                Text(field.name)
            } icon: {
                Image(field.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                    .foregroundStyle(.accent)
            }
        }
    }
}
