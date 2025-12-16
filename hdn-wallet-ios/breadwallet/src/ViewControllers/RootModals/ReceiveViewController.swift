//
//  ReceiveViewController.swift
//  breadwallet
//
//  Created by Adrian Corscadden on 2016-11-30.
//  Copyright © 2016 breadwallet LLC. All rights reserved.
//

import UIKit

private let qrSize: CGFloat = 186.0
private let smallButtonHeight: CGFloat = 32.0
private let buttonPadding: CGFloat = 20.0
private let smallSharePadding: CGFloat = 12.0
private let largeSharePadding: CGFloat = 20.0

typealias PresentShare = (String, UIImage) -> Void

class ReceiveViewController : UIViewController, Subscriber, Trackable {

    //MARK - Public
    var presentEmail: PresentShare?
    var presentText: PresentShare?

    init(currency: CurrencyDef, isRequestAmountVisible: Bool) {
        self.currency = currency
        self.isRequestAmountVisible = isRequestAmountVisible
        super.init(nibName: nil, bundle: nil)
    }

    //MARK - Private
    private let currency: CurrencyDef
    
    private let functionSegment = UISegmentedControl(items: [S.Send.send, S.Send.receive])
    private let qrCode = UIImageView()
    private let address = UILabel(font: .customBody(size: 14.0))
    private let addressPopout = InViewAlert(type: .primary)
    private let copy = BRDButton(title: S.Receive.copy, type: .tertiary)
//    private let share = BRDButton(title: S.Receive.share, type: .tertiary, image: #imageLiteral(resourceName: "Share"))
    private let share = BRDButton(title: S.Receive.share, type: .secondary)
    private let sharePopout = InViewAlert(type: .secondary)
    private let border = UIView()
    private let request = BRDButton(title: S.Receive.request, type: .secondary)
    private let addressButton = UIButton(type: .system)
    private var topSharePopoutConstraint: NSLayoutConstraint?
    fileprivate let isRequestAmountVisible: Bool
    private var requestTop: NSLayoutConstraint?
    private var requestBottom: NSLayoutConstraint?

    override func viewDidLoad() {
        addSubviews()
        addConstraints()
        setStyle()
        addActions()
        setupCopiedMessage()
        setupShareButtons()
        Store.subscribe(self, selector: { $0[self.currency]?.receiveAddress != $1[self.currency]?.receiveAddress }, callback: { _ in
            self.setReceiveAddress()
        })
    }

    private func addSubviews() {
        view.addSubview(functionSegment)
        view.addSubview(qrCode)
        view.addSubview(address)
        view.addSubview(addressPopout)
        view.addSubview(copy)
        view.addSubview(share)
        view.addSubview(sharePopout)
        view.addSubview(border)
        view.addSubview(request)
        view.addSubview(addressButton)
    }

    private func addConstraints() {
        functionSegment.layer.cornerRadius = 5.0
        functionSegment.backgroundColor = .white
        functionSegment.tintColor = .red
        functionSegment.selectedSegmentIndex = 1
        functionSegment.addTarget(self, action: #selector(changeFunction), for: .valueChanged)
        functionSegment.constrain([
            functionSegment.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            functionSegment.topAnchor.constraint(equalTo: view.topAnchor, constant: C.padding[3]),
            functionSegment.widthAnchor.constraint(equalToConstant: view.frame.width * 0.6),
            functionSegment.heightAnchor.constraint(equalToConstant: functionSegment.frame.height)])
        
        qrCode.constrain([
            qrCode.constraint(.width, constant: qrSize),
            qrCode.constraint(.height, constant: qrSize),
            qrCode.topAnchor.constraint(equalTo: functionSegment.bottomAnchor, constant: C.padding[2]),
//            qrCode.constraint(.top, toView: view, constant: C.padding[4]),
            qrCode.constraint(.centerX, toView: view) ])
        address.constrain([
            address.constraint(toBottom: qrCode, constant: C.padding[1]),
            address.constraint(.leading, toView: view, constant: C.padding[2]),
            address.constraint(.trailing, toView: view, constant: -C.padding[2]) ])
        addressPopout.heightConstraint = addressPopout.constraint(.height, constant: 0.0)
        addressPopout.constrain([
            addressPopout.constraint(toBottom: address, constant: 0.0),
            addressPopout.constraint(.centerX, toView: view),
            addressPopout.constraint(.width, toView: view),
            addressPopout.heightConstraint ])
        copy.constrain([
            copy.constraint(toBottom: addressPopout, constant: C.padding[2]),
            copy.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: C.padding[2]),
            copy.trailingAnchor.constraint(equalTo: share.leadingAnchor, constant: -C.padding[2]),
            copy.widthAnchor.constraint(equalTo: share.widthAnchor),
            copy.constraint(.height, constant: C.Sizes.buttonHeight)
            ])
        share.constrain([
            share.constraint(toBottom: addressPopout, constant: C.padding[2]),
//            share.constraint(.centerX, toView: view),
            share.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -C.padding[2]),
//            share.constraint(.width, constant: qrSize),
//            share.constraint(.height, constant: smallButtonHeight)
            share.constraint(.height, constant: C.Sizes.buttonHeight)
            ])
        sharePopout.heightConstraint = sharePopout.constraint(.height, constant: 0.0)
        topSharePopoutConstraint = sharePopout.constraint(toBottom: share, constant: largeSharePadding)
        sharePopout.constrain([
            topSharePopoutConstraint,
            sharePopout.constraint(.centerX, toView: view),
            sharePopout.constraint(.width, toView: view),
            sharePopout.heightConstraint ])
        border.constrain([
            border.constraint(.width, toView: view),
            border.constraint(toBottom: sharePopout, constant: 0.0),
            border.constraint(.centerX, toView: view),
            border.constraint(.height, constant: 1.0) ])
        requestTop = request.constraint(toBottom: border, constant: C.padding[3])
        requestBottom = request.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: E.isIPhoneX ? -C.padding[5] : -C.padding[2])
        request.constrain([
            requestTop,
            request.constraint(.leading, toView: view, constant: C.padding[2]),
            request.constraint(.trailing, toView: view, constant: -C.padding[2]),
            request.constraint(.height, constant: C.Sizes.buttonHeight),
            requestBottom ])
        addressButton.constrain([
            addressButton.leadingAnchor.constraint(equalTo: address.leadingAnchor, constant: -C.padding[1]),
            addressButton.topAnchor.constraint(equalTo: qrCode.topAnchor),
            addressButton.trailingAnchor.constraint(equalTo: address.trailingAnchor, constant: C.padding[1]),
            addressButton.bottomAnchor.constraint(equalTo: address.bottomAnchor, constant: C.padding[1]) ])
    }

    private func setStyle() {
        view.backgroundColor = .white
        address.textColor = .grayTextTint
        address.textAlignment = .center
//        address.adjustsFontSizeToFitWidth = true
//        address.minimumScaleFactor = 0.7
        address.numberOfLines = 0
        address.lineBreakMode = .byCharWrapping
        border.backgroundColor = .secondaryBorder
        share.isToggleable = true
        if !isRequestAmountVisible {
            border.isHidden = true
            request.isHidden = true
            request.constrain([
                request.heightAnchor.constraint(equalToConstant: 0.0) ])
            requestTop?.constant = 0.0
            requestBottom?.constant = 0.0
        }
        sharePopout.clipsToBounds = true
        addressButton.setBackgroundImage(UIImage.imageForColor(.secondaryShadow), for: .highlighted)
        addressButton.layer.cornerRadius = 4.0
        addressButton.layer.masksToBounds = true
        setReceiveAddress()
    }

    private func setReceiveAddress() {
        guard let addressText = currency.state?.receiveAddress else { return }
        address.text = currency.matches(Currencies.bch) ? addressText.bCashAddr : addressText
        qrCode.image = UIImage.qrCode(data: "\(address.text!)".data(using: .utf8)!, color: CIColor(color: .black))?
            .resize(CGSize(width: qrSize, height: qrSize))!
    }

    @objc private func changeFunction(sender: UISegmentedControl) {
        switch sender.selectedSegmentIndex {
        case 0:
            guard let modalTransitionDelegate = self.parent?.transitioningDelegate as? ModalTransitionDelegate else { return }
            modalTransitionDelegate.reset()
            self.dismiss(animated: true, completion: {
                Store.perform(action: RootModalActions.Present(modal: .send(currency: self.currency)))
            })
            break
        default:
            break
        }
    }
    
    private func addActions() {
        addressButton.tap = { [weak self] in
            self?.addressTapped()
        }
        if isRequestAmountVisible {
            request.tap = { [weak self] in
                guard let `self` = self, let modalTransitionDelegate = self.parent?.transitioningDelegate as? ModalTransitionDelegate else { return }
                modalTransitionDelegate.reset()
                self.dismiss(animated: true, completion: {
                    Store.perform(action: RootModalActions.Present(modal: .requestAmount(currency: self.currency)))
                })
            }
        }
        share.addTarget(self, action: #selector(ReceiveViewController.shareTapped), for: .touchUpInside)
        copy.addTarget(self, action: #selector(addressTapped), for: .touchUpInside)
    }

    private func setupCopiedMessage() {
        let copiedMessage = UILabel(font: .customMedium(size: 14.0))
        copiedMessage.textColor = .white
        copiedMessage.text = S.Receive.copied
        copiedMessage.textAlignment = .center
        addressPopout.contentView = copiedMessage
    }

    private func setupShareButtons() {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        let email = BRDButton(title: S.Receive.emailButton, type: .secondary)
        let text = BRDButton(title: S.Receive.textButton, type: .secondary)
        container.addSubview(email)
        container.addSubview(text)
        email.constrain([
            email.constraint(.leading, toView: container, constant: C.padding[2]),
            email.constraint(.top, toView: container, constant: buttonPadding),
            email.constraint(.bottom, toView: container, constant: -buttonPadding),
            email.trailingAnchor.constraint(equalTo: container.centerXAnchor, constant: -C.padding[1]) ])
        text.constrain([
            text.constraint(.trailing, toView: container, constant: -C.padding[2]),
            text.constraint(.top, toView: container, constant: buttonPadding),
            text.constraint(.bottom, toView: container, constant: -buttonPadding),
            text.leadingAnchor.constraint(equalTo: container.centerXAnchor, constant: C.padding[1]) ])
        sharePopout.contentView = container
        email.addTarget(self, action: #selector(ReceiveViewController.emailTapped), for: .touchUpInside)
        text.addTarget(self, action: #selector(ReceiveViewController.textTapped), for: .touchUpInside)
    }

    @objc private func shareTapped() {
        toggle(alertView: sharePopout, shouldAdjustPadding: true)
        if addressPopout.isExpanded {
            toggle(alertView: addressPopout, shouldAdjustPadding: false)
        }
    }

    @objc private func addressTapped() {
        guard let text = address.text else { return }
        saveEvent("receive.copiedAddress")
        UIPasteboard.general.string = text
        toggle(alertView: addressPopout, shouldAdjustPadding: false, shouldShrinkAfter: true)
        if sharePopout.isExpanded {
            toggle(alertView: sharePopout, shouldAdjustPadding: true)
        }
    }

    @objc private func emailTapped() {
        presentEmail?(address.text!, qrCode.image!)
    }

    @objc private func textTapped() {
        presentText?(address.text!, qrCode.image!)
    }

    private func toggle(alertView: InViewAlert, shouldAdjustPadding: Bool, shouldShrinkAfter: Bool = false) {
        share.isEnabled = false
        address.isUserInteractionEnabled = false

        var deltaY = alertView.isExpanded ? -alertView.height : alertView.height
        if shouldAdjustPadding {
            if deltaY > 0 {
                deltaY -= (largeSharePadding - smallSharePadding)
            } else {
                deltaY += (largeSharePadding - smallSharePadding)
            }
        }

        if alertView.isExpanded {
            alertView.contentView?.isHidden = true
        }

        UIView.spring(C.animationDuration, animations: {
            if shouldAdjustPadding {
                let newPadding = self.sharePopout.isExpanded ? largeSharePadding : smallSharePadding
                self.topSharePopoutConstraint?.constant = newPadding
            }
            alertView.toggle()
            self.parent?.view.layoutIfNeeded()
        }, completion: { _ in
            alertView.isExpanded = !alertView.isExpanded
            self.share.isEnabled = true
            self.address.isUserInteractionEnabled = true
            alertView.contentView?.isHidden = false
            if shouldShrinkAfter {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: {
                    if alertView.isExpanded {
                        self.toggle(alertView: alertView, shouldAdjustPadding: shouldAdjustPadding)
                    }
                })
            }
        })
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension ReceiveViewController : ModalDisplayable {
    var faqArticleId: String? {
        return ArticleIds.receiveBitcoin
    }
    
    var faqCurrency: CurrencyDef? {
        return currency
    }

    var modalTitle: String {
        return "\(S.Receive.title) \(currency.name) \(currency.code)"
    }
}
