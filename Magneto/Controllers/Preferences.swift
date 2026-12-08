//
//  Preferences.swift
//  Magneto
//
//  Created by Stanislas Chevallier on 28/11/2018.
//  Copyright © 2018 Syan.
//

import UIKit
import SYKit
import Shush

extension NSNotification.Name {
    static let clientsChanged = Notification.Name("Preferences.clientsChanged")
    static let searchAPIChanged = Notification.Name("Preferences.searchAPI")
}

@Observable
final class Preferences {
    // MARK: Init
    static let shared = Preferences()

    // MARK: Clients
    @ObservationIgnored
    @ShushValues(prefix: "clients-", sortedBy: \.id, order: .asc, notification: .clientsChanged)
    var clients: [Client]

    func clientWithIdentifier(_ identifier: String) -> Client? {
        return clients.first { $0.id == identifier }
    }

    func addClient(_ client: Client) {
        _clients.insert(client)
    }

    func removeClient(_ client: Client) {
        _clients.remove(client)
    }

    // MARK: Suggestions
    @ObservationIgnored
    @ShushValues(prefix: "history-", sortedBy: \.date, order: .desc)
    var history: [HistoryItem]

    func addHistory(_ value: String) {
        // remove old elements
        history.dropFirst(80).forEach { oldItem in
            _history.remove(oldItem)
        }

        // insert our item
        _history.insert(HistoryItem(search: value))
    }

    func prevSearches(matching input: String?) -> [String] {
        let filter = input?.lowercased() ?? ""
        return history.filter { $0.matches(filter) }.map(\.search)
    }

    func clearPrevSearches() {
        _history.clear()
    }

    // MARK: API
    @ObservationIgnored
    @ShushValue(key: "search_api", defaultValue: .tpb, notification: .searchAPIChanged)
    var searchAPI: SearchAPIKind
}
