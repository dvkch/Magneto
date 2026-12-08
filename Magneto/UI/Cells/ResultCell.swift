//
//  ResultCell.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//

import SwiftUI
import Flow

struct ResultCell: View {
    let result: any SearchResult
    let query: String

    let tapped: (SearchResultVariant) -> Void
    let encounteredError: (AppError) -> Void

    @State private var isLoading: Bool = false
    @State private var variants: [any SearchResultVariant]?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    title
                    details
                }

                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .foregroundStyle(.text)
                }
            }
            
            if let variants = result.variants {
                HFlow(alignment: .center, itemSpacing: 8, rowSpacing: 8) {
                    ForEach(variants, id: \.name) { variant in
                        Button {
                            tapped(variant)
                        } label: {
                            if let size = variant.size {
                                Text("\(variant.name) (\(size))")
                                    .textCase(.uppercase)
                            }
                            else {
                                Text(variant.name)
                                    .textCase(.uppercase)
                            }
                        }
                        .foregroundStyle(.textAlt)
                        .background(RoundedRectangle(cornerRadius: 4).stroke(.textAlt, lineWidth: 1))
                    }
                }
            }
            
        }
        .onAppear() {
            variants = result.variants
        }
        .onTapGesture {
            runMainAction()
        }
        .animation(.default, value: variants?.map(\.name))
    }
    
    private var title: Text {
        let separators = CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "().-–—_,/:=+"))
        let queryWords = query.components(separatedBy: separators).filter(\.isNotEmpty)
        let name = AttributedString(result.name).highlighting(queryWords, with: .accent)

        if result.verified {
            return Text("\(Text(name)) \(Text("✔️").font(.caption2))")
        }
        return Text(name)
    }

    @ViewBuilder
    private var details: some View {
        let variant = variants?.unique
        HStack(spacing: 0) {
            if let added = result.added {
                Text(added)
                    .fontWeight(result.recentness == .new ? .bold : result.recentness == .recent ? .semibold : .regular)
            }
            if let size = variant?.size {
                if result.added != nil { Text(", ") }
                Text(size)
            }
            if let seeders = variant?.seeders, let leechers = variant?.leechers {
                if result.added != nil || variant?.size != nil { Text(", ") }
                Text(String(seeders)).foregroundStyle(.seeder)
                Text("/").foregroundStyle(.gray)
                Text(String(leechers)).foregroundStyle(.leecher)
            }
        }
        .font(.footnote)
        .foregroundStyle(.textAlt)
    }

    func runMainAction() {
        if let variant = variants?.unique {
            tapped(variant)
        }
        else if variants == nil {
            loadVariants()
        }
    }

    func loadVariants() {
        isLoading = true

        result.loadVariants()
            .onFailure {
                isLoading = false
                encounteredError($0)
            }
            .onSuccess { _ in
                isLoading = false
                variants = result.variants
            }
    }
}
