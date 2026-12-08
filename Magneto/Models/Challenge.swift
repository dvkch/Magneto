//
//  Challenge.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import SwiftUI
import WebKit

@MainActor
@Observable
final class Challenge: Identifiable {
    let page = WebPage()
    private(set) var html: String?
    private(set) var isFinished = false
    private let completion: (Result<String, AppError>) -> Void

    init(url: URL, completion: @escaping (Result<String, AppError>) -> Void) {
        self.completion = completion
        page.load(URLRequest(url: url))
        Task {
            while !isFinished {
                try? await Task.sleep(for: .seconds(1))
                await checkContent()
            }
        }
    }

    func finish(_ result: Result<String, AppError>) {
        guard !isFinished else { return }
        isFinished = true

        Task {
            if case .success = result {
                await shareSessionWithSearchAPI()
            }
            page.stopLoading()
            completion(result)
            if ChallengeCenter.shared.visible === self {
                ChallengeCenter.shared.visible = nil
            }
        }
    }

    private func checkContent() async {
        guard !page.isLoading, !isFinished else { return }
        guard let html = try? await page.callJavaScript("return document.documentElement.outerHTML") as? String else { return }
        self.html = html
        if !html.contains("src=\"https://challenges.cloudflare.com/turnstile/") {
            finish(.success(html))
        }
    }

    /// Gives SearchAPI the cookies (including Cloudflare's clearance) and the User-Agent they were issued for,
    /// so the following requests pass without a new challenge.
    private func shareSessionWithSearchAPI() async {
        if let userAgent = try? await page.callJavaScript("return navigator.userAgent") as? String {
            SearchAPI.webUserAgent = userAgent
        }
        let cookies = await WKWebsiteDataStore.default().httpCookieStore.allCookies()
        cookies.forEach { HTTPCookieStorage.shared.setCookie($0) }
    }
}
