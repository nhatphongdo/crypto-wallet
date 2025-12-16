//
//  AddressCell.swift
//  breadwallet
//
//  Created by Adrian Corscadden on 2016-12-16.
//  Copyright © 2016 breadwallet LLC. All rights reserved.
//

import UIKit

class AddressCell : UIView {

    init(currency: CurrencyDef) {
        self.currency = currency
        super.init(frame: .zero)
        setupViews()
    }

    var address: String? {
        return contentLabel.text
    }

    var didBeginEditing: (() -> Void)?
    var didReceivePaymentRequest: ((PaymentRequest) -> Void)?

    func setContent(_ content: String?) {
        contentLabel.text = content
        textField.text = content
    }

    var isEditable = false {
        didSet {
            gr.isEnabled = isEditable
        }
    }

    let textField = UITextField()
    let paste = BRDButton(title: S.Send.pasteLabel, type: .secondary)
//    let scan = BRDButton(title: S.Send.scanLabel, type: .tertiary)
    let scan = BRDButton(title: "", type: .blackTransparent, image: #imageLiteral(resourceName: "icon_qr"))
    fileprivate let contentLabel = UILabel(font: .customBody(size: 14.0), color: .darkText)
    private let label = UILabel(font: .customBody(size: 16.0))
    fileprivate let gr = UITapGestureRecognizer()
    fileprivate let tapView = UIView()
    private let border = UIView(color: .secondaryShadow)
    
    fileprivate let currency: CurrencyDef

    private func setupViews() {
        addSubviews()
        addConstraints()
        setInitialData()
    }

    private func addSubviews() {
        addSubview(label)
        addSubview(contentLabel)
        addSubview(textField)
        addSubview(tapView)
        addSubview(border)
        addSubview(paste)
        addSubview(scan)
    }

    private func addConstraints() {
        label.constrain([
            label.constraint(.centerY, toView: paste),
            label.constraint(.leading, toView: self, constant: C.padding[2]) ])
        contentLabel.constrain([
            contentLabel.constraint(.leading, toView: label),
            contentLabel.topAnchor.constraint(equalTo: paste.bottomAnchor, constant: C.padding[1]),
            contentLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -C.padding[2]),
            contentLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -C.padding[2]),
//            contentLabel.constraint(toBottom: label, constant: 0.0),
//            contentLabel.trailingAnchor.constraint(equalTo: paste.leadingAnchor, constant: -C.padding[1])
            ])
        textField.constrain([
            textField.constraint(.leading, toView: label),
            textField.topAnchor.constraint(equalTo: paste.bottomAnchor, constant: C.padding[1]),
            textField.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -C.padding[2]),
//            textField.constraint(toBottom: label, constant: 0.0),
//            textField.trailingAnchor.constraint(equalTo: paste.leadingAnchor, constant: -C.padding[1])
            ])
        tapView.constrain([
            tapView.leadingAnchor.constraint(equalTo: contentLabel.leadingAnchor),
            tapView.trailingAnchor.constraint(equalTo: contentLabel.trailingAnchor),
            tapView.topAnchor.constraint(equalTo: contentLabel.topAnchor),
            tapView.bottomAnchor.constraint(equalTo: contentLabel.bottomAnchor),
//            tapView.leadingAnchor.constraint(equalTo: leadingAnchor),
//            tapView.topAnchor.constraint(equalTo: topAnchor),
//            tapView.bottomAnchor.constraint(equalTo: bottomAnchor),
//            tapView.trailingAnchor.constraint(equalTo: paste.leadingAnchor)
            ])
        scan.constrain([
            scan.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -C.padding[2]),
            scan.widthAnchor.constraint(equalToConstant: 44),
            scan.centerYAnchor.constraint(equalTo: paste.centerYAnchor)
//            scan.centerYAnchor.constraint(equalTo: centerYAnchor)
            ])
        paste.constrain([
            paste.topAnchor.constraint(equalTo: topAnchor, constant: C.padding[2]),
//            paste.centerYAnchor.constraint(equalTo: centerYAnchor),
            paste.trailingAnchor.constraint(equalTo: scan.leadingAnchor, constant: -C.padding[1]) ])
        border.constrain([
            border.leadingAnchor.constraint(equalTo: leadingAnchor),
            border.bottomAnchor.constraint(equalTo: bottomAnchor),
            border.trailingAnchor.constraint(equalTo: trailingAnchor),
            border.heightAnchor.constraint(equalToConstant: 1.0) ])
    }

    private func setInitialData() {
        label.text = S.Send.toLabel
        label.isUserInteractionEnabled = true
        textField.font = contentLabel.font
        textField.textColor = contentLabel.textColor
        textField.isHidden = true
        textField.returnKeyType = .done
        textField.delegate = self
        textField.clearButtonMode = .whileEditing
        textField.autocorrectionType = .no
        textField.autocapitalizationType = .none
        textField.keyboardType = .asciiCapable
        label.textColor = .grayTextTint
        contentLabel.numberOfLines = 0
        contentLabel.lineBreakMode = .byCharWrapping

        textField.editingChanged = strongify(self) { myself in
            myself.contentLabel.text = myself.textField.text
        }
        
        //GR to start editing label
        gr.addTarget(self, action: #selector(didTap))
        tapView.addGestureRecognizer(gr)
        let tap = UITapGestureRecognizer(target: self, action: #selector(didTap))
        label.addGestureRecognizer(tap)
    }

    @objc private func didTap() {
        textField.becomeFirstResponder()
        contentLabel.isHidden = true
        textField.isHidden = false
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension AddressCell : UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        didBeginEditing?()
        contentLabel.isHidden = true
        gr.isEnabled = false
        tapView.isUserInteractionEnabled = false
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        contentLabel.isHidden = false
        textField.isHidden = true
        gr.isEnabled = true
        tapView.isUserInteractionEnabled = true
        contentLabel.text = textField.text
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if let request = PaymentRequest(string: string, currency: currency) {
            didReceivePaymentRequest?(request)
            return false
        } else {
            return true
        }
    }
}
