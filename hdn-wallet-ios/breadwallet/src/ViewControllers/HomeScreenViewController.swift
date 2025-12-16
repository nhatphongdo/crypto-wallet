//
//  HomeScreenViewController.swift
//  breadwallet
//
//  Created by Adrian Corscadden on 2017-11-27.
//  Copyright © 2017 breadwallet LLC. All rights reserved.
//

import UIKit
import BRCore
import MachO

class HomeScreenViewController : UIViewController, Subscriber, Trackable {
    
    var primaryWalletManager: BTCWalletManager? {
        didSet {
            setInitialData()
            setupSubscriptions()
            assetList.reload()
            attemptShowPrompt()
        }
    }
    
    private let applicationController: ApplicationController
//    private let assetList = AssetListTableView()
    private let assetList = AssetListCollectionView(collectionViewLayout: UICollectionViewFlowLayout())
    private let pager = Pager()
    private let headerView: NormalHeaderView
    private let subHeaderView = UIView()
    private let logo = UIImageView(image:#imageLiteral(resourceName: "LogoGradient"))
    private let total = UILabel(font: .customBold(size: 30.0), color: .white)
    private let totalHeader = UILabel(font: .customBody(size: 16.0), color: .transparentWhiteText)
    private let debugLabel = UILabel(font: .customBody(size: 12.0), color: .transparentWhiteText) // debug info
    private let prompt = UIView()
    private var promptHiddenConstraint: NSLayoutConstraint!
    private let toolbar = UIToolbar()
    private let transitionDelegate = ModalTransitionDelegate(type: .transactionDetail)
    private var transactionsTableView: TransactionsTableViewController!
    private let transactionsLabel = UILabel(font: .customBody(size: 20.0), color: .white)
    private let searchButton = UIButton(type: .system)
    private let transactionHeader = UIView()
    private let searchHeaderview: SearchHeaderView = {
        let view = SearchHeaderView()
        view.isHidden = true
        return view
    }()
    private let headerContainer = UIView()
    private let currency: CurrencyDef?
    private var headerHeightConstraint: NSLayoutConstraint?

    var didSelectCurrency : ((CurrencyDef) -> Void)?
    var didTapAddWallet: (() -> Void)?
    var didTapBuy: (() -> Void)?
    var didTapTrade: (() -> Void)?
    var didTapMenu: (() -> Void)?

    // MARK: -
    
    init(applicationController: ApplicationController, primaryWalletManager: BTCWalletManager?) {
        self.primaryWalletManager = primaryWalletManager
        self.applicationController = applicationController
        self.headerView = NormalHeaderView(title: S.HomeScreen.title)
        self.currency = nil
        super.init(nibName: nil, bundle: nil)
        self.transactionsTableView = TransactionsTableViewController(didSelectTransaction: didSelectTransaction)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        if !E.isSimulator {
            var s = stat()
            var isJailbroken = (stat("/bin/sh", &s) == 0) ? true : false
            for i in 0..<_dyld_image_count() {
                guard !isJailbroken else { break }
                // some anti-jailbreak detection tools re-sandbox apps, so do a secondary check for any MobileSubstrate dyld images
                if strstr(_dyld_get_image_name(i), "MobileSubstrate") != nil {
                    isJailbroken = true
                }
            }
            NotificationCenter.default.addObserver(forName: .UIApplicationWillEnterForeground, object: nil, queue: nil) { note in
                self.showJailbreakWarnings(isJailbroken: isJailbroken)
            }
            showJailbreakWarnings(isJailbroken: isJailbroken)
        }
        
        assetList.didSelectCurrency = didSelectCurrency
        assetList.didTapAddWallet = didTapAddWallet
        assetList.didDisplaying = { item in
            self.pager.currentPage = item
            let currency = Store.state.displayCurrencies[item]
            self.setCurrency(currency: currency)
        }
        addSubviews()
        addConstraints()
        setInitialData()
        setupSubscriptions()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        DispatchQueue.main.asyncAfter(deadline: .now() + promptDelay) { [weak self] in
            self?.attemptShowPrompt()
        }
        updateTotalAssets()
    }
    
    public func setCurrency(currency: CurrencyDef) {
        guard let walletManager = self.applicationController.getWalletsManager()[currency.code] else { return }
        if walletManager.peerManager?.connectionStatus == BRPeerStatusDisconnected {
            DispatchQueue.walletQueue.async { [weak self] in
                walletManager.peerManager?.connect()
            }
        }
        
        self.transactionsTableView.setCurrency(currency: currency, walletManager: walletManager)
    }
    
    public func reloadTransactions() {
        let currency = Store.state.displayCurrencies[self.pager.currentPage]
        self.setCurrency(currency: currency)
    }
    
    // MARK: Setup

    private func addSubviews() {
        view.addSubview(headerView)
        view.addSubview(subHeaderView)
        subHeaderView.addSubview(totalHeader)
        subHeaderView.addSubview(total)
        subHeaderView.addSubview(logo)
        subHeaderView.addSubview(debugLabel)
        view.addSubview(prompt)
        view.addSubview(pager)
        view.addSubview(headerContainer)
        transactionHeader.addSubview(transactionsLabel)
        transactionHeader.addSubview(searchButton)
        headerContainer.addSubview(transactionHeader)
        headerContainer.addSubview(searchHeaderview)
//        view.addSubview(toolbar)
    }

    private func addConstraints() {
        let headerHeight: CGFloat = 44.0
        let subHeaderHeight: CGFloat = 30.0
        let toolbarHeight: CGFloat = 74.0
        
        headerView.constrain([
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.topAnchor.constraint(equalTo: view.topAnchor, constant: UIApplication.shared.statusBarFrame.height),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: headerHeight) ])

        if #available(iOS 11.0, *) {
//            subHeaderView.constrain([
//                subHeaderView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//                subHeaderView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 0.0),
//                subHeaderView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
//                subHeaderView.heightAnchor.constraint(equalToConstant: subHeaderHeight) ])
        } else {
//            subHeaderView.constrain([
//                subHeaderView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//                subHeaderView.topAnchor.constraint(equalTo: topLayoutGuide.bottomAnchor, constant: 0.0),
//                subHeaderView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
//                subHeaderView.heightAnchor.constraint(equalToConstant: subHeaderHeight) ])
        }
        
        subHeaderView.constrain([
            subHeaderView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            subHeaderView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 0.0),
            subHeaderView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            subHeaderView.heightAnchor.constraint(equalToConstant: subHeaderHeight) ])
        
        logo.constrain([
            logo.leadingAnchor.constraint(equalTo: subHeaderView.leadingAnchor, constant: C.padding[2]),
            logo.bottomAnchor.constraint(equalTo: subHeaderView.bottomAnchor, constant: -C.padding[2]),
            logo.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.25),
            logo.heightAnchor.constraint(equalTo: logo.widthAnchor, multiplier: 230.0/772.0)
            ])
        logo.isHidden = true
        
        total.constrain([
//            total.trailingAnchor.constraint(equalTo: subHeaderView.trailingAnchor, constant: -C.padding[2]),
//            total.centerYAnchor.constraint(equalTo: logo.centerYAnchor)
            total.leadingAnchor.constraint(equalTo: totalHeader.trailingAnchor, constant: C.padding[2]),
            total.trailingAnchor.constraint(equalTo: subHeaderView.trailingAnchor, constant: -C.padding[2]),
            total.topAnchor.constraint(equalTo: subHeaderView.topAnchor)
            ])
        totalHeader.constrain([
//            totalHeader.trailingAnchor.constraint(equalTo: total.trailingAnchor),
//            totalHeader.bottomAnchor.constraint(equalTo: total.topAnchor, constant: 0.0)
            totalHeader.leadingAnchor.constraint(equalTo: subHeaderView.leadingAnchor, constant: C.padding[2]),
            totalHeader.centerYAnchor.constraint(equalTo: total.centerYAnchor)
            ])
        
        debugLabel.constrain([
            debugLabel.leadingAnchor.constraint(equalTo: logo.leadingAnchor),
            debugLabel.bottomAnchor.constraint(equalTo: totalHeader.bottomAnchor)
            ])
        debugLabel.isHidden = true
        
        promptHiddenConstraint = prompt.heightAnchor.constraint(equalToConstant: 0.0)
        prompt.constrain([
            prompt.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            prompt.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            prompt.topAnchor.constraint(equalTo: subHeaderView.bottomAnchor),
            promptHiddenConstraint
            ])
        
        addChildViewController(assetList, layout: {
            assetList.view.constrain([
                assetList.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                assetList.view.topAnchor.constraint(equalTo: prompt.bottomAnchor, constant: C.padding[1]),
                assetList.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                assetList.view.heightAnchor.constraint(equalToConstant: 120.0)])
        })
//                assetList.view.bottomAnchor.constraint(equalTo: toolbar.topAnchor)])
//        })
        
        pager.constrain([
            pager.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pager.topAnchor.constraint(equalTo: assetList.view.bottomAnchor)
            ])
        
        headerHeightConstraint = headerContainer.heightAnchor.constraint(equalToConstant: 50.0)
        headerContainer.constrain([
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerContainer.topAnchor.constraint(equalTo: pager.bottomAnchor, constant: C.padding[1]),
            headerHeightConstraint
            ])
        transactionHeader.constrain(toSuperviewEdges: nil)
        searchHeaderview.constrain(toSuperviewEdges: nil)
        transactionsLabel.constrain([
            transactionsLabel.leadingAnchor.constraint(equalTo: transactionHeader.leadingAnchor, constant: C.padding[2]),
            transactionsLabel.centerYAnchor.constraint(equalTo: transactionHeader.centerYAnchor)
            ])
        searchButton.constrain([
            searchButton.trailingAnchor.constraint(equalTo: transactionHeader.trailingAnchor, constant: -C.padding[2]),
            searchButton.centerYAnchor.constraint(equalTo: transactionHeader.centerYAnchor)
            ])
        
        addChildViewController(transactionsTableView, layout: {
            if #available(iOS 11.0, *) {
                transactionsTableView.view.constrain([
                    transactionsTableView.view.topAnchor.constraint(equalTo: headerContainer.bottomAnchor),
//                    transactionsTableView.view.bottomAnchor.constraint(equalTo: footerView.topAnchor),
                    transactionsTableView.view.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
                    transactionsTableView.view.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
                    transactionsTableView.view.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)])
            } else {
                transactionsTableView.view.constrain([
                    transactionsTableView.view.topAnchor.constraint(equalTo: headerContainer.bottomAnchor),
//                    transactionsTableView.view.bottomAnchor.constraint(equalTo: footerView.topAnchor),
                    transactionsTableView.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                    transactionsTableView.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                    transactionsTableView.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)])
            }
        })
        
//        if #available(iOS 11.0, *) {
//            toolbar.constrain([
//                toolbar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
//                toolbar.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: -C.padding[1]),
//                toolbar.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: C.padding[1]),
//                toolbar.heightAnchor.constraint(equalToConstant: toolbarHeight) ])
//        } else {
//            toolbar.constrain([
//                toolbar.bottomAnchor.constraint(equalTo: view.bottomAnchor),
//                toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: -C.padding[1]),
//                toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: C.padding[1]),
//                toolbar.heightAnchor.constraint(equalToConstant: toolbarHeight) ])
//        }
    }

    private func setInitialData() {
        view.backgroundColor = .darkBackground
        subHeaderView.backgroundColor = .darkBackground
        subHeaderView.clipsToBounds = false
        
        navigationItem.titleView = UIView()
        navigationController?.navigationBar.isTranslucent = true
        navigationController?.navigationBar.shadowImage = #imageLiteral(resourceName: "TransparentPixel")
        navigationController?.navigationBar.setBackgroundImage(#imageLiteral(resourceName: "TransparentPixel"), for: .default)
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(image: #imageLiteral(resourceName: "menu_icon"), style: .plain, target: self, action: #selector(menu))
        navigationItem.leftBarButtonItem?.tintColor = .white
        
        totalHeader.text = S.HomeScreen.totalAssets
        totalHeader.textAlignment = .left
        total.textAlignment = .left
        total.text = "0"
        title = ""
        
        transactionsLabel.text = S.HomeScreen.lastTransactions
        searchButton.setImage(#imageLiteral(resourceName: "search_icon"), for: .normal)
        searchButton.tintColor = .white
        searchButton.tap = showSearchHeaderView
        
        if E.isTestnet && !E.isScreenshots {
            debugLabel.text = "(Testnet)"
//            debugLabel.isHidden = false
            debugLabel.isHidden = true
        } else {
            debugLabel.isHidden = true
        }
        
//        setupToolbar()
        updateTotalAssets()
        
        pager.numberOfPages = Store.state.displayCurrencies.count
        pager.currentPage = 0
        
        searchHeaderview.didCancel = hideSearchHeaderView
        searchHeaderview.didChangeFilters = { [weak self] filters in
            self?.transactionsTableView.filters = filters
        }
    }
    
    private func setupToolbar() {
        let buttons = [(S.HomeScreen.buy, #imageLiteral(resourceName: "buy"), #selector(buy)),
                       (S.HomeScreen.trade, #imageLiteral(resourceName: "trade"), #selector(trade)),
                       (S.HomeScreen.menu, #imageLiteral(resourceName: "menu"), #selector(menu))].map { (title, image, selector) -> UIBarButtonItem in
                        let button = UIButton.vertical(title: title, image: image)
                        button.tintColor = .navigationTint
                        button.addTarget(self, action: selector, for: .touchUpInside)
                        return UIBarButtonItem(customView: button)
        }
        
        let paddingWidth = C.padding[2]
        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        
        toolbar.items = [
            flexibleSpace,
            buttons[0],
            flexibleSpace,
            buttons[1],
            flexibleSpace,
            buttons[2],
            flexibleSpace
        ]
        
        let buttonWidth = (view.bounds.width - (paddingWidth * CGFloat(buttons.count+1))) / CGFloat(buttons.count)
        let buttonHeight = CGFloat(44.0)
        buttons.forEach {
            $0.customView?.frame = CGRect(x: 0, y: 0, width: buttonWidth, height: buttonHeight)
        }
        
        toolbar.isTranslucent = false
        toolbar.barTintColor = .navigationBackground
    }
    
    private func setupSubscriptions() {
        Store.unsubscribe(self)
        
        Store.subscribe(self, selector: {
            var result = false
            let oldState = $0
            let newState = $1
            $0.displayCurrencies.forEach { currency in
                result = result || oldState[currency]?.balance != newState[currency]?.balance
                result = result || oldState[currency]?.currentRate?.rate != newState[currency]?.currentRate?.rate
            }
            return result
        },
                        callback: { _ in
                            self.updateTotalAssets()
        })
        
        // prompts
        Store.subscribe(self, name: .didUpgradePin, callback: { _ in
            if self.currentPrompt?.type == .upgradePin {
                self.currentPrompt = nil
            }
        })
        Store.subscribe(self, name: .didEnableShareData, callback: { _ in
            if self.currentPrompt?.type == .shareData {
                self.currentPrompt = nil
            }
        })
        Store.subscribe(self, name: .didWritePaperKey, callback: { _ in
            if self.currentPrompt?.type == .paperKey {
                self.currentPrompt = nil
            }
        })
        
        Store.subscribe(self, name: .showStatusBar, callback: { _ in
            self.reloadTransactions()
        })
    }
    
    private func updateTotalAssets() {
        let fiatTotal: Decimal = Store.state.displayCurrencies.map {
            guard let balance = Store.state[$0]?.balance,
                let rate = Store.state[$0]?.currentRate else { return 0.0 }
            let amount = Amount(amount: balance,
                                currency: $0,
                                rate: rate)
            return amount.fiatValue
            }.reduce(0.0, +)
        let format = NumberFormatter()
        format.isLenient = true
        format.numberStyle = .currency
        format.generatesDecimalNumbers = true
        format.negativeFormat = format.positiveFormat.replacingCharacters(in: format.positiveFormat.range(of: "#")!, with: "-#")
        format.currencySymbol = Store.state[Currencies.btc]?.currentRate?.currencySymbol ?? ""
        self.total.text = format.string(from: fiatTotal as NSDecimalNumber)
    }
    
    private func didSelectTransaction(transactions: [Transaction], selectedIndex: Int) -> Void {
        let transactionDetails = TxDetailViewController(transaction: transactions[selectedIndex])
        transactionDetails.modalPresentationStyle = .overCurrentContext
        transactionDetails.transitioningDelegate = transitionDelegate
        transactionDetails.modalPresentationCapturesStatusBarAppearance = true
        present(transactionDetails, animated: true, completion: nil)
    }
    
    private func showJailbreakWarnings(isJailbroken: Bool) {
        guard isJailbroken else { return }
        guard let walletManager = self.applicationController.getWalletsManager()[(currency?.code)!] else { return }
        let totalSent = walletManager.wallet?.totalSent ?? 0
        let message = totalSent > 0 ? S.JailbreakWarnings.messageWithBalance : S.JailbreakWarnings.messageWithBalance
        let alert = UIAlertController(title: S.JailbreakWarnings.title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: S.JailbreakWarnings.ignore, style: .default, handler: nil))
        if totalSent > 0 {
            alert.addAction(UIAlertAction(title: S.JailbreakWarnings.wipe, style: .default, handler: nil)) //TODO - implement wipe
        } else {
            alert.addAction(UIAlertAction(title: S.JailbreakWarnings.close, style: .default, handler: { _ in
                exit(0)
            }))
        }
        present(alert, animated: true, completion: nil)
    }
    
    private func showSearchHeaderView() {
        headerHeightConstraint?.constant = 120.0
        UIView.transition(from: self.transactionHeader,
                          to: self.searchHeaderview,
                          duration: C.animationDuration,
                          options: [.transitionFlipFromBottom, .showHideTransitionViews, .curveEaseOut],
                          completion: { _ in
                            self.searchHeaderview.triggerUpdate()
        })
    }
    
    private func hideSearchHeaderView() {
        headerHeightConstraint?.constant = 50.0
        UIView.transition(from: self.searchHeaderview,
                          to: self.transactionHeader,
                          duration: C.animationDuration,
                          options: [.transitionFlipFromTop, .showHideTransitionViews, .curveEaseOut],
                          completion: { _ in
        })
    }
    
    // MARK: Actions
    
    @objc private func buy() {
        saveEvent("currency.didTapBuyBitcoin", attributes: [:])
        didTapBuy?()
    }
    
    @objc private func trade() {
        saveEvent("currency.didTapTrade", attributes: [:])
        didTapTrade?()
    }
    
    @objc private func menu() { didTapMenu?() }
    
    // MARK: - Prompt
    
    private let promptDelay: TimeInterval = 0.6
    
    private var currentPrompt: Prompt? {
        didSet {
            if currentPrompt != oldValue {
                var afterFadeOut: TimeInterval = 0.0
                if let oldPrompt = oldValue {
                    afterFadeOut = 0.15
                    UIView.animate(withDuration: 0.2, animations: {
                        oldValue?.alpha = 0.0
                    }, completion: { _ in
                        oldPrompt.removeFromSuperview()
                    })
                }
                
                if let newPrompt = currentPrompt {
                    newPrompt.alpha = 0.0
                    prompt.addSubview(newPrompt)
                    newPrompt.constrain(toSuperviewEdges: .zero)
                    prompt.layoutIfNeeded()
                    promptHiddenConstraint.isActive = false

                    // fade-in after fade-out and layout
                    UIView.animate(withDuration: 0.2, delay: afterFadeOut + 0.15, options: .curveEaseInOut, animations: {
                        newPrompt.alpha = 1.0
                    })
                } else {
                    promptHiddenConstraint.isActive = true
                }
                
                // layout after fade-out
                UIView.animate(withDuration: 0.2, delay: afterFadeOut, options: .curveEaseInOut, animations: {
                    self.view.layoutIfNeeded()
                })
            }
        }
    }
    
    private func attemptShowPrompt() {
        guard let walletManager = primaryWalletManager else {
            currentPrompt = nil
            return
        }
        if let type = PromptType.nextPrompt(walletManager: walletManager) {
            self.saveEvent("prompt.\(type.name).displayed")
            currentPrompt = Prompt(type: type)
            currentPrompt!.dismissButton.tap = { [unowned self] in
                self.saveEvent("prompt.\(type.name).dismissed")
                self.currentPrompt = nil
            }
            currentPrompt!.continueButton.tap = { [unowned self] in
                // TODO:BCH move out of home screen
                if let trigger = type.trigger(currency: Currencies.btc) {
                    Store.trigger(name: trigger)
                }
                self.saveEvent("prompt.\(type.name).trigger")
                self.currentPrompt = nil
            }
            if type == .biometrics {
                UserDefaults.hasPromptedBiometrics = true
            }
            if type == .shareData {
                UserDefaults.hasPromptedShareData = true
            }
        } else {
            currentPrompt = nil
        }
    }
    
    // MARK: -

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
