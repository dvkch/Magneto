//
//  TrafficView.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//

import SwiftUI

struct TrafficView: View {
    let color: Color
    
    @ScaledMetric private var size: CGFloat = 12
    
    var body: some View {
        let borderSize = (size / 8).rounded()
        
        Circle()
            .fill(color)
            .stroke(.black.opacity(0.3), lineWidth: borderSize)
            .frame(width: size, height: size)
            .padding(borderSize)
    }
}
