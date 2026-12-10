//
//  Action.swift
//  Magneto
//
//  Created by syan on 18/05/2023.
//  Copyright © 2023 Syan.
//

import SwiftUI

struct Action {
    let title: String
    let icon: ImageResource
    let color: Color
    let destructive: Bool
    let closure: () -> ()
    
    init(title: String, icon: ImageResource, color: Color = .accent, destructive: Bool = false, closure: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.color = color
        self.destructive = destructive
        self.closure = closure
    }
}

extension Action {
    func button(forSwipe: Bool) -> some View {
        // in swipe actions, a destructive role makes SwiftUI animate the row away immediately,
        // which we don't want when a confirmation follows: the tint already conveys it
        Button(role: destructive && !forSwipe ? .destructive : nil, action: closure) {
            Label {
                Text(title)
            } icon: {
                Image(icon)
                    .renderingMode(.template)
            }
        }
        .tint(forSwipe ? color : nil)
        .buttonSizing(.fitted)
    }
}
