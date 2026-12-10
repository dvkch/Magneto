//
//  AuthenticationAlert.swift
//  Magneto
//
//  Created by syan on 09/12/2026.
//

import SwiftUI

struct AuthenticationAlert: ViewModifier {
    @Bindable var authentication: AuthenticationCenter

    func body(content: Content) -> some View {
        content
            .alert(
                S(.alertAuthTitle),
                isPresented: Binding(
                    get: { authentication.client != nil },
                    set: { if !$0 { authentication.cancel() } }
                ),
                presenting: authentication.client
            ) { _ in
                TextField(S(.clientUsername), text: $authentication.username)
                    .textContentType(.username)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif

                SecureField(S(.clientPassword), text: $authentication.password)
                    .textContentType(.password)

                Button(S(.actionCancel), role: .cancel) {
                    authentication.cancel()
                }

                Button(S(.actionLogin)) {
                    authentication.login()
                }
            } message: { client in
                Text(S(.alertAuthMessage(client.name)))
            }
    }
}

extension View {
    func authenticationAlert(_ authentication: AuthenticationCenter) -> some View {
        modifier(AuthenticationAlert(authentication: authentication))
    }
}
