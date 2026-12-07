//
//  Client+UI.swift
//  Magneto
//
//  Created by Stanislas Chevallier on 03/12/2018.
//  Copyright © 2018 Syan.
//

import UIKit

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

        var image: UIImage? {
            switch self {
            case .name:     return .icon(.bookmark)
            case .host:     return .icon(.network)
            case .port:     return .icon(.number)
            case .label:    return .icon(.tag)
            case .username: return .icon(.user)
            case .password: return .icon(.secret)
            }
        }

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
    }
}

extension Client {
    func stringValue(for field: FormField) -> String? {
        switch field {
        case .name:     return name
        case .host:     return host
        case .port:     return port.map(String.init)
        case .label:    return label
        case .username: return username
        case .password: return password
        }
    }

    func intValue(for field: FormField) -> Int? {
        switch field {
        case .name:     return nil
        case .host:     return nil
        case .port:     return port
        case .label:    return nil
        case .username: return nil
        case .password: return nil
        }
    }

    func setValue(_ value: Any, for field: FormField) {
        switch field {
        case .name:     name = (value as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? name
        case .host:     host = (value as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? host
        case .port:     port = (value as? Int) ?? port
        case .label:    label = (value as? String)?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
        case .username: username = (value as? String)?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
        case .password: password = (value as? String)?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
        }
    }
}
