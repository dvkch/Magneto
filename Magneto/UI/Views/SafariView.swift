//
//  SafariView.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

#if canImport(UIKit)
import SwiftUI
import SafariServices

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        return SFSafariViewController(url: url)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

#endif
