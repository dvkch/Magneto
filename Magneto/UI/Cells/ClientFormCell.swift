//
//  ClientFormCell.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//

import SwiftUI

struct ClientFormCell: View {
    let field: Client.FormField
    var value: Binding<String>
    
    @ScaledMetric private var imageSize: CGFloat = 16
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 8) {
                Image(field.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: imageSize, height: imageSize)
                    .accessibilityHidden(true)
                
                Text(field.name)
                    .foregroundStyle(.text)
            }
            
            TextField(text: value) {
                Text(field.placeholder)
                    .foregroundStyle(.textAlt)
            }
            .keyboardType(field.keyboardType)
            .textContentType(field.textContentType)
        }
    }
}
