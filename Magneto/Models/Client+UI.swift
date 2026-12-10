//
//  Client+UI.swift
//  Magneto
//
//  Created by syan on 03/12/2018.
//

import Foundation
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

extension Client {
    enum FormField : CaseIterable {
        case name, host, port, label, username, password

        var name: String {
            switch self {
            case .name:     return S(.clientName)
            case .host:     return S(.clientHost)
            case .port:     return S(.clientPort)
            case .label:    return S(.clientLabel)
            case .username: return S(.clientUsername)
            case .password: return S(.clientPassword)
            }
        }

        var placeholder: String {
            switch self {
            case .name:     return S(.clientNamePlaceholder)
            case .host:     return S(.clientHostPlaceholder)
            case .port:     return S(.clientPortPlaceholder)
            case .label:    return S(.clientLabelPlaceholder)
            case .username: return S(.clientUsernamePlaceholder)
            case .password: return S(.clientPasswordPlaceholder)
            }
        }

        var image: ImageResource {
            switch self {
            case .name:     return .bookmark
            case .host:     return .network
            case .port:     return .number
            case .label:    return .tag
            case .username: return .person
            case .password: return .eyes
            }
        }

#if canImport(UIKit)
        var keyboardType: UIKeyboardType {
            switch self {
            case .name:     return .default
            case .host:     return .URL
            case .port:     return .numberPad
            case .label:    return .default
            case .username: return .default
            case .password: return .default
            }
        }

        var textContentType: UITextContentType? {
            switch self {
            case .name:     return nil
            case .host:     return .URL
            case .port:     return nil
            case .label:    return nil
            case .username: return .username
            case .password: return .password
            }
        }
#else
        var textContentType: NSTextContentType? {
            switch self {
            case .name:     return nil
            case .host:     return .URL
            case .port:     return nil
            case .label:    return nil
            case .username: return .username
            case .password: return .password
            }
        }
#endif

        var isSecure: Bool {
            switch self {
            case .name:     return false
            case .host:     return false
            case .port:     return false
            case .label:    return false
            case .username: return false
            case .password: return true
            }
        }
    }
}

extension Client {
    enum FormError {
        case missing, invalid, missingIfHas(otherField: FormField)

        func message(for field: FormField) -> String {
            switch self {
            case .missing:                      return S(.errorFormMissing(field.name))
            case .invalid:                      return S(.errorFormInvalid(field.name))
            case .missingIfHas(let otherField): return S(.errorFormMissingIfHas(field.name, otherField.name))
            }
        }
    }

    var formErrors: [FormField: FormError] {
        var errors = [FormField: FormError]()
        if name.isEmpty {
            errors[.name] = .missing
        }
        if host.isEmpty {
            errors[.host] = .missing
        }
        if (password ?? "").isNotEmpty && (username ?? "").isEmpty {
            errors[.username] = .missingIfHas(otherField: .password)
        }
        return errors
    }
}
