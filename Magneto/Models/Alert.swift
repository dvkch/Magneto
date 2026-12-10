//
//  Alert.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//

import Foundation
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

struct Alert {
    let title: String
    let message: String?
    let action: String?
    let destructive: Bool
    let dismissTitle: String
    let completion: @MainActor (_ confirmed: Bool) -> Void

    init(
        title: String,
        message: String? = nil,
        action: String? = nil,
        destructive: Bool = false,
        dismissTitle: String = S(.actionClose),
        completion: @escaping @MainActor (_ confirmed: Bool) -> Void = { _ in }
    ) {
        self.title = title
        self.message = message
        self.action = action
        self.destructive = destructive
        self.dismissTitle = dismissTitle
        self.completion = completion
    }

    init?(title: String, error: AppError) {
        if case .cancelled = error {
            return nil
        }
        self.init(title: title, message: error.localizedDescription)
    }

    init(deleteClient client: Client, confirmed: @escaping @MainActor () -> Void) {
        self.init(
            title: S(.alertClientDeleteTitle),
            message: S(.alertClientDeleteMessage(client.name)),
            action: S(.actionDelete),
            destructive: true,
            dismissTitle: S(.actionCancel)
        ) { accepted in
            if accepted {
                confirmed()
            }
        }
    }

    static var updateAvailable: Alert {
        Alert(
            title: S(.alertUpdateTitle),
            message: S(.alertUpdateMessage),
            action: S(.actionUpdate),
            dismissTitle: S(.actionCancel)
        ) { update in
            if update {
                #if canImport(UIKit)
                UIApplication.shared.open(AppAPI.updateURL)
                #else
                NSWorkspace.shared.open(AppAPI.updateURL)
                #endif
            }
        }
    }
}
