//
//  ClientCell.swift
//  Magneto
//
//  Created by syan on 07/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//

import SwiftUI
import Disco

struct ClientCell: View {
    let client: Client
    let forcedStatus: HostStatusManager.HostStatus?
    let disclosureIndex: Int?
    
    @State private var status: HostStatusManager.HostStatus = .unknown
    
    private let statusChangedPublisher = NotificationCenter.default.publisher(for: .hostStatusChanged)
    
    var body: some View {
        HStack(spacing: 8) {
            badge

            VStack(alignment: .leading, spacing: 4) {
                Text(client.name)
                    .foregroundStyle(.text)
                Text([client.host, String(client.portOrDefault)].joined(separator: ":"))
                    .foregroundStyle(.textAlt)
            }
            
            if let disclosureIndex {
                DisclosureView(index: disclosureIndex)
            }
        }
        .onAppear() {
            status = HostStatusManager.shared.status(for: .init(host: client.host, port: client.portOrDefault))
        }
        .onReceive(statusChangedPublisher) { _ in
            status = HostStatusManager.shared.status(for: .init(host: client.host, port: client.portOrDefault))
        }
    }
    
    @ViewBuilder
    private var badge: some View {
        let status = forcedStatus ?? HostStatusManager.shared.status(for: .init(host: client.host, port: client.portOrDefault))

        switch status {
        case .online:
            TrafficView(color: .trafficGreen)

        case .offline:
            TrafficView(color: .trafficGrey)

        case .unknown:
            ProgressView()
                .progressViewStyle(.circular)
                .foregroundStyle(.text)
        }

        /*
         // TODO: magnet
        if kind.isOpenURL {
             nameLabel.text = S(.clientsOpenurlLine1)
             hostLabel.text = S(.clientsOpenurlLine2)
         
         nameLabel.text = S(.clientsAddcustomLine1)
         hostLabel.text = S(.clientsAddcustomLine2)


                statusImageView.image = .icon(.openMagnet)?.withTintColor(.seeder, renderingMode: .alwaysOriginal)
                activityIndicator.stopAnimating()
        }
         */
    }
}
