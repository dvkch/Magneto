//
//  RowLabel.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import SwiftUI

struct RowLabel<Leading: View, Trailing: View>: View {
    let title: String
    let subtitle: String?
    let leading: () -> Leading
    let trailing: () -> Trailing

    init(
        title: String,
        subtitle: String? = nil,
        @ViewBuilder leading: @escaping () -> Leading,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) {
        self.title = title
        self.subtitle = subtitle
        self.leading = leading
        self.trailing = trailing
    }

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .center, spacing: 8) {
                    leading()
                    Text(verbatim: title)
                        .foregroundStyle(.text)
                        .lineLimit(1)
                }
                if let subtitle {
                    Text(verbatim: subtitle)
                        .foregroundStyle(.textAlt)
                        .font(.footnote)
                }
            }

            Spacer(minLength: 0)

            trailing()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
    }
}

extension RowLabel where Leading == EmptyView {
    init(title: String, subtitle: String? = nil, @ViewBuilder trailing: @escaping () -> Trailing) {
        self.init(title: title, subtitle: subtitle, leading: { EmptyView() }, trailing: trailing)
    }
}
