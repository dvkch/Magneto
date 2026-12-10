//
//  Image+SY.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI

extension ImageResource {
    static func chevronRight(index: Int) -> Self {
        return [
            .chevronRight0, .chevronRight1, .chevronRight2,
            .chevronRight3, .chevronRight4, .chevronRight5,
            .chevronRight6, .chevronRight7, .chevronRight8,
            .chevronRight9, .chevronRight10, .chevronRight11
        ].image(at: index)
    }
    
    static func close(index: Int) -> Self {
        return [.xmark0, .xmark1, .xmark2, .xmark3].image(at: index)
    }
}

private extension Array where Element == ImageResource {
    func image(at index: Int) -> Element {
        return self[index % count]
    }
}

extension ImageResource {
    @MainActor
    func forcingSize(_ size: CGSize?) -> Image {
        guard let size else { return Image(self) }

        let renderer = ImageRenderer(
            content: Image(self)
                .resizable()
                .scaledToFit()
                .frame(width: size.width, height: size.height)
        )
        renderer.scale = 2
        
        #if os(macOS)
        guard let image = renderer.nsImage else { return Image(self) }
        image.isTemplate = true
        return Image(nsImage: image)
        #else
        guard let image = renderer.uiImage else { return Image(self) }
        return Image(uiImage: image.withRenderingMode(.alwaysTemplate))
        #endif
    }
}
