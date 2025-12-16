//
//  TxAddressCell.swift
//  breadwallet
//
//  Created by Ehsan Rezaie on 2017-12-20.
//  Copyright © 2017 breadwallet LLC. All rights reserved.
//

import UIKit

class TxAddressCell: TxDetailRowCell {
    
    // MARK: Views
    
    private let addressButton = UIButton(type: .system)
    
    // MARK: - Init
    
    override func addSubviews() {
        super.addSubviews()
        container.addSubview(addressButton)
    }
    
    override func addConstraints() {
        super.addConstraints()
        
        addressButton.constrain([
            addressButton.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: C.padding[1]),
            addressButton.constraint(.trailing, toView: container),
            addressButton.constraint(.top, toView: container),
            addressButton.constraint(.bottom, toView: container)
            ])
    }
    
    override func setupStyle() {
        super.setupStyle()
        addressButton.titleLabel?.font = .customBody(size: 14.0)
        addressButton.titleLabel?.adjustsFontSizeToFitWidth = true
        addressButton.titleLabel?.minimumScaleFactor = 0.7
        addressButton.titleLabel?.lineBreakMode = .byTruncatingMiddle
        addressButton.titleLabel?.textAlignment = .right
        addressButton.tintColor = .darkGray
        
        addressButton.tap = strongify(self) { myself in
            myself.addressButton.tempDisable()
            Store.trigger(name: .lightWeightAlert(S.Receive.copied))
            UIPasteboard.general.string = myself.addressButton.titleLabel?.text
        }
    }
    
    func set(address: String, isTransaction: Bool, viewModel: TxDetailViewModel) {
        addressButton.setTitle(address, for: .normal)
        if (isTransaction) {
            addressButton.tap = strongify(self) { myself in
                myself.addressButton.tempDisable()
                Store.trigger(name: .lightWeightAlert(S.Receive.copied))
                UIPasteboard.general.string = myself.addressButton.titleLabel?.text
                
                // Open in browser
                var url = ""
                if (E.isTestnet) {
                    if let tx = viewModel.tx as? BtcTransaction {
                        url = "https://test-insight.bitpay.com/tx/" + address
                    }
                    else {
                        url = "https://ropsten.etherscan.io/tx/" + address
                    }
                }
                else {
                    if let tx = viewModel.tx as? BtcTransaction {
                        url = "https://explorer.bitcoin.com/btc/search/" + address
                    }
                    else {
                        url = "https://etherscan.io/tx/" + address
                    }
                }
                
                Store.trigger(name: .presentUrl(url))
            }
        }
    }

}
