//
//  CurrencyConverterViewController.swift
//  breadwallet
//
//  Created by Chang's Macbook on 10/28/18.
//  Copyright © 2018 breadwallet LLC. All rights reserved.
//

import UIKit

class CurrencyConverterViewController: UIViewController, Trackable, UITextFieldDelegate {

    init() {
        self.headerView = NormalHeaderView(title: S.Settings.converterTitle, leftIcon: #imageLiteral(resourceName: "Back"), rightIcon: #imageLiteral(resourceName: "reset"))
        super.init(nibName: nil, bundle: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(notification:)), name: .UIKeyboardWillShow, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(notification:)), name: .UIKeyboardWillHide, object: nil)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private let headerView: NormalHeaderView
    private let topView = CustomGradientView(start: UIColor.red, end: UIColor.red.withAlphaComponent(0.4))
    private let bottomView = CustomGradientView(start: UIColor.fromHex("001822"), end: UIColor.fromHex("132530").withAlphaComponent(0.4))
    private let switchButton = UIButton.image(image: #imageLiteral(resourceName: "switch_button"), accessibilityLabel: "Swap")
    private let fromEdit = TintTextField()
    private let topBorder = UIView(color: .disabledWhiteText)
    private let toEdit = TintTextField()
    private let bottomBorder = UIView(color: .disabledWhiteText)
    private let fromCurrency = CurrentListTableViewController(backgroundColor: UIColor.fromHex("001822").withAlphaComponent(0.5))
    private let toCurrency = CurrentListTableViewController(backgroundColor: UIColor.fromHex("FFFFFF").withAlphaComponent(0.5))
    private var topViewTopAnchor: NSLayoutConstraint?
    private var bottomViewBottomAnchor: NSLayoutConstraint?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        addSubviews()
        addConstraints()
        setInitialData()
    }

    private func addSubviews() {
        view.addSubview(headerView)
        view.addSubview(topView)
        view.addSubview(bottomView)
        view.addSubview(switchButton)
        topView.addSubview(fromEdit)
        topView.addSubview(topBorder)
        addChildViewController(fromCurrency)
        topView.addSubview(fromCurrency.view)
        topView.layoutIfNeeded()
        fromCurrency.didMove(toParentViewController: self)
        bottomView.addSubview(toEdit)
        bottomView.addSubview(bottomBorder)
        addChildViewController(toCurrency)
        bottomView.addSubview(toCurrency.view)
        bottomView.layoutIfNeeded()
        toCurrency.didMove(toParentViewController: self)
    }
    
    private func addConstraints() {
        let headerHeight: CGFloat = 44.0
        
        headerView.constrain([
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.topAnchor.constraint(equalTo: view.topAnchor, constant: UIApplication.shared.statusBarFrame.height),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: headerHeight) ])
        
        topViewTopAnchor = topView.topAnchor.constraint(equalTo: headerView.bottomAnchor)
        topView.constrain([
            topView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topViewTopAnchor,
            topView.heightAnchor.constraint(equalTo: bottomView.heightAnchor)
            ])
        
        bottomViewBottomAnchor = bottomView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        bottomView.constrain([
            bottomView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomView.topAnchor.constraint(equalTo: topView.bottomAnchor),
            bottomViewBottomAnchor
            ])
        
        switchButton.constrain([
            switchButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -C.padding[2]),
            switchButton.centerYAnchor.constraint(equalTo: topView.bottomAnchor)
            ])
        
        fromEdit.constrain([
            fromEdit.leadingAnchor.constraint(equalTo: topView.leadingAnchor, constant: C.padding[2]),
            fromEdit.trailingAnchor.constraint(equalTo: fromCurrency.view.leadingAnchor, constant: -C.padding[2]),
            fromEdit.centerYAnchor.constraint(equalTo: topView.centerYAnchor)
            ])
        
        fromCurrency.view.constrain([
            fromCurrency.view.trailingAnchor.constraint(equalTo: topView.trailingAnchor, constant: -C.padding[2]),
            fromCurrency.view.centerYAnchor.constraint(equalTo: topView.centerYAnchor),
            fromCurrency.view.widthAnchor.constraint(equalToConstant: 70),
            fromCurrency.view.heightAnchor.constraint(greaterThanOrEqualToConstant: 140),
            fromCurrency.view.bottomAnchor.constraint(equalTo: switchButton.topAnchor, constant: -C.padding[4])
            ])
        topBorder.constrain([
            topBorder.leadingAnchor.constraint(equalTo: fromEdit.leadingAnchor),
            topBorder.trailingAnchor.constraint(equalTo: fromEdit.trailingAnchor),
            topBorder.topAnchor.constraint(equalTo: fromEdit.bottomAnchor, constant: 2.0),
            topBorder.heightAnchor.constraint(equalToConstant: 1.0)
            ])
        
        toEdit.constrain([
            toEdit.leadingAnchor.constraint(equalTo: bottomView.leadingAnchor, constant: C.padding[2]),
            toEdit.trailingAnchor.constraint(equalTo: toCurrency.view.leadingAnchor, constant: -C.padding[2]),
            toEdit.centerYAnchor.constraint(equalTo: bottomView.centerYAnchor)
            ])
        toCurrency.view.constrain([
            toCurrency.view.trailingAnchor.constraint(equalTo: bottomView.trailingAnchor, constant: -C.padding[2]),
            toCurrency.view.centerYAnchor.constraint(equalTo: bottomView.centerYAnchor),
            toCurrency.view.widthAnchor.constraint(equalToConstant: 70),
            toCurrency.view.heightAnchor.constraint(greaterThanOrEqualToConstant: 140),
            toCurrency.view.topAnchor.constraint(equalTo: switchButton.bottomAnchor, constant: C.padding[4])
            ])
        bottomBorder.constrain([
            bottomBorder.leadingAnchor.constraint(equalTo: toEdit.leadingAnchor),
            bottomBorder.trailingAnchor.constraint(equalTo: toEdit.trailingAnchor),
            bottomBorder.topAnchor.constraint(equalTo: toEdit.bottomAnchor, constant: 2.0),
            bottomBorder.heightAnchor.constraint(equalToConstant: 1.0)
            ])
    }
    
    private func setInitialData() {
        view.backgroundColor = .darkBackground
        
        fromEdit.font = UIFont.customBold(size: 30)
        fromEdit.textColor = .white
        fromEdit.tintColor = .white
        fromEdit.returnKeyType = .done
        fromEdit.delegate = self
        fromEdit.clearButtonMode = .whileEditing
        fromEdit.autocorrectionType = .no
        fromEdit.autocapitalizationType = .none
        fromEdit.keyboardType = .decimalPad
        
        toEdit.font = UIFont.customBold(size: 30)
        toEdit.textColor = .red
        toEdit.tintColor = .white
        toEdit.returnKeyType = .done
        toEdit.delegate = self
        toEdit.clearButtonMode = .whileEditing
        toEdit.autocorrectionType = .no
        toEdit.autocapitalizationType = .none
        toEdit.keyboardType = .decimalPad
        
        fromCurrency.selectedIndex = 0
        toCurrency.selectedIndex = 2
        
        headerView.didLeftTap = { [weak self] in
            self?.dismiss(animated: true, completion: {})
        }
        
        headerView.didRightTap = { [weak self] in
            self?.fromEdit.text = ""
            self?.toEdit.text = ""
            self?.fromCurrency.selectedIndex = 0
            self?.toCurrency.selectedIndex = 2
        }
        
        fromEdit.editingChanged = strongify(self) { myself in
            myself.convert(isFrom: true)
        }
        
        toEdit.editingChanged = strongify(self) { myself in
            myself.convert(isFrom: false)
        }
        
        fromCurrency.didSelectCurrency = { rate in
            self.convert(isFrom: true)
        }
        
        toCurrency.didSelectCurrency = { rate in
            self.convert(isFrom: false)
        }
        
        switchButton.tap = {
            let temp = self.fromCurrency.selectedIndex
            self.fromCurrency.selectedIndex = self.toCurrency.selectedIndex
            self.toCurrency.selectedIndex = temp
            self.convert(isFrom: true)
        }
        
        let tap1 = UITapGestureRecognizer(target: self, action: #selector(viewTapped))
        tap1.cancelsTouchesInView = false
        topView.addGestureRecognizer(tap1)
        let tap2 = UITapGestureRecognizer(target: self, action: #selector(viewTapped))
        tap2.cancelsTouchesInView = false
        bottomView.addGestureRecognizer(tap2)
    }
    
    @objc private func viewTapped() {
        view.endEditing(true)
    }
    
    private func convert(isFrom: Bool) {
        guard let fromRate = fromCurrency.selectedRate else { return }
        guard let toRate = toCurrency.selectedRate else { return }
        
        let fromValue = Double(fromEdit.text ?? "") ?? 0
        let toValue = Double(toEdit.text ?? "") ?? 0
        
        if isFrom {
            let result = fromValue * toRate.rate / fromRate.rate
            toEdit.text = String(format: "%f", result)
        } else {
            let result = toValue * fromRate.rate / toRate.rate
            fromEdit.text = String(format: "%f", result)
        }
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
    
    @objc private func keyboardWillShow(notification: Notification) {
        guard let userInfo = notification.userInfo else { return }
        guard let frameValue = userInfo[UIKeyboardFrameEndUserInfoKey] as? NSValue else { return }
        if toEdit.isFirstResponder {
            topViewTopAnchor?.constant = -frameValue.cgRectValue.height
            bottomViewBottomAnchor?.constant = -frameValue.cgRectValue.height
        }
    }
    
    @objc private func keyboardWillHide(notification: Notification) {
        topViewTopAnchor?.constant = 0.0
        bottomViewBottomAnchor?.constant = 0.0
    }
}
