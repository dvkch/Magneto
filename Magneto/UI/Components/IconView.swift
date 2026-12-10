//
//  IconView.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import SwiftUI

struct IconView: View {
    let resource: ImageResource
    let color: Color
    let size: CGFloat

    @ScaledMetric private var scale: CGFloat = 1

    init(_ resource: ImageResource, color: Color, size: CGFloat = 16) {
        self.resource = resource
        self.color = color
        self.size = size
    }

    var body: some View {
        Image(resource)
            .resizable()
            .scaledToFit()
            .frame(width: size * scale, height: size * scale)
            .foregroundStyle(color)
    }
}
