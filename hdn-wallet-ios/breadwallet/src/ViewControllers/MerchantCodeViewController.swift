//
//  MerchantCodeViewController.swift
//  breadwallet
//
//  Created by Chang's Macbook on 10/28/18.
//  Copyright © 2018 breadwallet LLC. All rights reserved.
//

import UIKit

class MerchantCodeViewController: UIViewController, Trackable {
    
    init(walletManagers: [String: WalletManager]) {
        self.headerView = NormalHeaderView(title: S.Settings.merchantTitle, leftIcon: #imageLiteral(resourceName: "Back"))
        self.walletManagers = walletManagers
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private var walletManagers: [String: WalletManager]
    private let qrSize: CGFloat = 186.0
    private let headerView: NormalHeaderView
    private let qrContainer = UIView()
    private let qrCode = UIImageView()
    private let message = UILabel(font: .customBody(size: 15.0))
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        addSubviews()
        addConstraints()
        setInitialData()
    }
    
    private func addSubviews() {
        view.addSubview(headerView)
        view.addSubview(qrContainer)
        qrContainer.addSubview(qrCode)
        view.addSubview(message)
    }
    
    private func addConstraints() {
        let headerHeight: CGFloat = 44.0
        
        headerView.constrain([
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.topAnchor.constraint(equalTo: view.topAnchor, constant: UIApplication.shared.statusBarFrame.height),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: headerHeight) ])
        
        qrContainer.constrain([
            qrContainer.constraint(.width, constant: qrSize),
            qrContainer.constraint(.height, constant: qrSize),
            qrContainer.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: C.padding[2]),
            qrContainer.constraint(.centerX, toView: view) ])
        
        qrCode.constrain([
            qrCode.leadingAnchor.constraint(equalTo: qrContainer.leadingAnchor, constant: C.padding[1]),
            qrCode.trailingAnchor.constraint(equalTo: qrContainer.trailingAnchor, constant: -C.padding[1]),
            qrCode.topAnchor.constraint(equalTo: qrContainer.topAnchor, constant: C.padding[1]),
            qrCode.bottomAnchor.constraint(equalTo: qrContainer.bottomAnchor, constant: -C.padding[1]) ])
        
        message.constrain([
            message.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: C.padding[1]),
            message.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -C.padding[1]),
            message.topAnchor.constraint(equalTo: qrContainer.bottomAnchor, constant: C.padding[2])])
    }
    
    private func setInitialData() {
        view.backgroundColor = .darkBackground
        
        headerView.didLeftTap = { [weak self] in
            self?.dismiss(animated: true, completion: {})
        }
        
        message.textColor = .white
        message.textAlignment = .center
        message.numberOfLines = 0
        message.lineBreakMode = .byWordWrapping
        message.text = S.Settings.merchantDescription
        
        qrContainer.backgroundColor = .white
        
        guard let address = (Store.state[Currencies.hdn]?.receiveAddress!) else { return }
        guard let authKey = (self.walletManagers[Currencies.btc.code]! as! BTCWalletManager).apiAuthKey else { return }
        print("Master public key: " + authKey)
        // cRcPX1Sz3V86gGktFn7uby25wZYZFhkUXJeW8F6TfLhSjPPMxe8f
        qrCode.image = UIImage.qrCode(data: "\(address);\(authKey)".data(using: .utf8)!, color: CIColor(color: .black))?
            .resize(CGSize(width: qrSize, height: qrSize))!
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
}
