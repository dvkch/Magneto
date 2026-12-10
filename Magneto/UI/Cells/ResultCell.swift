//
//  ResultCell.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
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

    private let animation: Animation = .easeOut(duration: 0.2)

    private var showsVariants: Bool {
        (variants?.count ?? 0) > 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    title
                    details
                }

                Spacer(minLength: 0)

                ProgressView()
                    .progressViewStyle(.circular)
                    .foregroundStyle(.text)
                    .opacity(isLoading ? 1 : 0)
            }

            HFlow(alignment: .center, itemSpacing: 8, rowSpacing: 8) {
                ForEach(Array(showsVariants ? (variants ?? []) : []).enumerated(), id: \.offset) { _, variant in
                    Button {
                        tapped(variant)
                    } label: {
                        Group {
                            if let size = variant.size {
                                Text("\(variant.name) (\(size))")
                            }
                            else {
                                Text(variant.name)
                            }
                        }
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(.textAlt)
                    .font(.footnote)
                    .background(RoundedRectangle(cornerRadius: 4).stroke(.textAlt, lineWidth: 1))
                    .padding(1) // keep border visible
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 8)
            .modifier(RevealModifier(progress: showsVariants ? 1 : 0))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle()) // allow tapping anywhere
        .onTapGesture {
            runMainAction()
        }
        .onAppear() {
            variants = result.variants
        }
    }

    private var title: Text {
        let separators = CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "().-–—_,/:=+"))
        let queryWords = query.components(separatedBy: separators).filter(\.isNotEmpty)
        let name = AttributedString(result.name).highlighting(queryWords, with: .accentLight)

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
        withAnimation(animation) {
            isLoading = true
        }

        Task {
            do throws(AppError) {
                try await result.loadVariants()
                withAnimation(animation) {
                    isLoading = false
                    variants = result.variants
                }
            }
            catch {
                withAnimation(animation) {
                    isLoading = false
                }
                encounteredError(error)
            }
        }
    }
}

/// Reveals its content by animating its visible height from 0 to its natural height.
/// The height is interpolated frame by frame (Animatable), so a List row resizes smoothly
/// instead of jumping. The content keeps its real size and is clipped, not squeezed.
private struct RevealModifier: ViewModifier, Animatable {
    var progress: CGFloat
    @State private var contentHeight: CGFloat = 0

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        content
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
            .frame(height: contentHeight * progress, alignment: .top)
            .clipped()
            .opacity(progress)
    }
}
