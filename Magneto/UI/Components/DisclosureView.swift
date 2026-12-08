//
//  DisclosureView.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//

import SwiftUI

struct DisclosureView: View {
    let index: Int
    
    @ScaledMetric var disclosureSize: CGFloat = 16
    
    var body: some View {
        Image(.chevronRight(index: index))
            .resizable()
            .scaledToFit()
            .frame(width: disclosureSize, height: disclosureSize)
            .foregroundStyle(.textAlt)
    }
}
