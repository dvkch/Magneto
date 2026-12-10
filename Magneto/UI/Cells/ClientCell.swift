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
    let open: () -> Void
    
    @State private var status: HostStatusManager.HostStatus = .unknown
    
    private let statusChangedPublisher = NotificationCenter.default.publisher(for: .hostStatusChanged)
    
    init(client: Client, forcedStatus: HostStatusManager.HostStatus?, disclosureIndex: Int?, open: @escaping () -> Void) {
        self.client = client
        self.forcedStatus = forcedStatus
        self.disclosureIndex = disclosureIndex
        self.open = open
        _status = State(initialValue: HostStatusManager.shared.status(for: .init(host: client.host, port: client.portOrDefault)))
    }
    
    var body: some View {
        Button {
            open()
        } label: {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .center, spacing: 8) {
                        badge
                            .frame(width: 16)

                        Text(client.name)
                            .foregroundStyle(.text)
                            .lineLimit(1)
                    }
                    Text(
                        [
                            client.host,
                            client.isPersisted ? String(client.portOrDefault) : client.port.map(String.init)
                        ].removingNils().joined(separator: ":")
                    )
                    .foregroundStyle(.textAlt)
                    .font(.footnote)
                }
                
                Spacer(minLength: 0)

                if let disclosureIndex {
                    DisclosureView(index: disclosureIndex)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .animation(.default, value: status)
        .onReceive(statusChangedPublisher) { notif in
            let host = HostStatusManager.Host(host: client.host, port: client.portOrDefault)
            guard (notif.object as? HostStatusManager.Host) == host else { return }
            status = HostStatusManager.shared.status(for: host)
        }
    }
    
    @ViewBuilder
    private var badge: some View {
        let displayedStatus = forcedStatus ?? status

        ZStack {
            TrafficView(color: displayedStatus == .online ? .trafficGreen : .trafficGrey)
                .opacity(displayedStatus == .unknown ? 0 : 1)

            ProgressView()
                .progressViewStyle(.circular)
                .foregroundStyle(.text)
                .opacity(displayedStatus == .unknown ? 1 : 0)
        }
        .animation(.default, value: displayedStatus)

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
