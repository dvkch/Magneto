//
//  ClientDiscovery.swift
//  Magneto
//
//  Created by syan on 10/12/2026.
//

import Foundation
import Observation
import Disco
import Network

@Observable
final class ClientDiscovery: NSObject {
    private(set) var addresses: [IPv4Address] = []
    private(set) var progress: Float = 0
    private(set) var isFinished = false
    private var hostnamesRevision = 0
    
    @ObservationIgnored private var finder: HostsFinder?
    @ObservationIgnored private var hostnamesObserver: NSObjectProtocol?
    
    func start() {
        guard finder == nil else { return }
        
        hostnamesObserver = NotificationCenter.default.addObserver(forName: .hostnameResolverUpdated, object: nil, queue: .main) { [weak self] _ in
            self?.hostnamesRevision += 1
        }
        
        let finder = HostsFinder(interfaces: IPv4Interface.availableInterfaces().filter(\.isLocal))
        finder.delegate = self
        finder.start()
        self.finder = finder
    }
    
    func stop() {
        finder?.stop()
        finder = nil
        if let hostnamesObserver {
            NotificationCenter.default.removeObserver(hostnamesObserver)
        }
        hostnamesObserver = nil
    }
    
    func client(for address: IPv4Address) -> Client {
        _ = hostnamesRevision // re-evaluated when a hostname gets resolved
        let host = address.stringRepresentation
        return Client(host: host, name: HostnameResolver.shared.hostname(for: host) ?? host)
    }
}

extension ClientDiscovery: HostsFinderDelegate {
    func hostsFinder(_ hostsFinder: HostsFinder, progressUpdated progress: Float) {
        self.progress = progress
    }

    func hostsFinder(_ hostsFinder: HostsFinder, found ip: IPv4Address) {
        addresses.append(ip)
        addresses.sort { $0.decimalRepresentation < $1.decimalRepresentation }
    }

    func hostsFinder(_ hostsFinder: HostsFinder, stopped completed: Bool) {
        progress = 1
        isFinished = true
    }
}
