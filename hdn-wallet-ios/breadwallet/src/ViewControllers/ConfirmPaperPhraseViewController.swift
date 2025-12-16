//
//  ConfirmPaperPhraseViewController.swift
//  breadwallet
//
//  Created by Adrian Corscadden on 2016-10-27.
//  Copyright © 2016 breadwallet LLC. All rights reserved.
//

import UIKit

class ConfirmPaperPhraseViewController : UIViewController {

    init(walletManager: BTCWalletManager, pin: String, callback: @escaping () -> Void) {
        self.pin = pin
        self.walletManager = walletManager
        self.callback = callback
        super.init(nibName: nil, bundle: nil)
        if !E.isIPhone4 {
            NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(notification:)), name: .UIKeyboardWillShow, object: nil)
            NotificationCenter.default.addObserver(self, selector: #selector(keyboardDidHide(notification:)), name: .UIKeyboardDidHide, object: nil)
        }
    }

    private let label = UILabel.wrapping(font: UIFont.customBody(size: 16.0))

    lazy private var confirmFirstPhrase: ConfirmPhraseView = { ConfirmPhraseView(text: String(format:S.ConfirmPaperPhrase.word, "\(self.indices.0 + 1)"), word: self.words[self.indices.0]) }()
    lazy private var confirmSecondPhrase: ConfirmPhraseView = { ConfirmPhraseView(text: String(format:S.ConfirmPaperPhrase.word, "\(self.indices.1 + 1)"), word: self.words[self.indices.1]) }()
    lazy private var confirmThirdPhrase: ConfirmPhraseView = { ConfirmPhraseView(text: String(format:S.ConfirmPaperPhrase.word, "\(self.indices.2 + 1)"), word: self.words[self.indices.2]) }()
    private let submit = BRDButton(title: S.Button.submit, type: .primary)
//    private let header = RadialGradientView(backgroundColor: .pink)
    private let header = UIView()
    private let pin: String
    private let walletManager: BTCWalletManager
    private let callback: () -> Void
    
    //Select 2 random indices from 1 to 10. The second number must
    //be at least one number away from the first.
    private let indices: (Int, Int, Int) = {
        func random() -> Int { return Int(arc4random_uniform(10) + 1) }
        let first = random()
        var second = random()
        while !(abs(Int32(second - first)) > 1) {
            second = random()
        }
        var third = random()
        while !(abs(Int32(third - first)) > 1 && abs(Int32(third - second)) > 1) {
            third = random()
        }
        return (first, second, third)
    }()
    lazy private var words: [String] = {
        guard let phraseString = self.walletManager.seedPhrase(pin: self.pin) else { return [] }
        return phraseString.components(separatedBy: " ")
    }()

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLoad() {
        view.backgroundColor = .darkBackground
        label.text = S.ConfirmPaperPhrase.label
        label.textColor = .white
        
        addSubviews()
        addConstraints()
        addButtonActions()

        confirmFirstPhrase.textField.becomeFirstResponder()

        NotificationCenter.default.addObserver(forName: .UIApplicationWillResignActive, object: nil, queue: nil) { [weak self] note in
            self?.dismiss(animated: true, completion: nil)
        }

        title = S.SecurityCenter.Cells.paperKeyTitle
        
        let faqButton = UIButton.buildFaqButton(articleId: ArticleIds.confirmPhrase)
        faqButton.tintColor = .white
//        navigationItem.rightBarButtonItems = [UIBarButtonItem.negativePadding, UIBarButtonItem(customView: faqButton)]
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }

    private func addSubviews() {
        view.addSubview(header)
        header.addSubview(label)
        view.addSubview(confirmFirstPhrase)
        view.addSubview(confirmSecondPhrase)
        view.addSubview(confirmThirdPhrase)
        view.addSubview(submit)
    }

    private func addConstraints() {
        header.constrainTopCorners(sidePadding: 0, topPadding: 0)
        header.constrain([
            header.constraint(.height, constant: E.isIPhone5 ? 150.0 : 180.0) ])
        label.constrainBottomCorners(sidePadding: C.padding[1], bottomPadding: C.padding[2])
        confirmFirstPhrase.constrain([
            confirmFirstPhrase.constraint(toBottom: header, constant: 0.0),
            confirmFirstPhrase.constraint(.width, toView: view, constant: 0.0),
            confirmFirstPhrase.constraint(.centerX, toView: view, constant: 0.0) ])
        confirmSecondPhrase.constrain([
            confirmSecondPhrase.constraint(toBottom: confirmFirstPhrase, constant: 0.0),
            confirmSecondPhrase.constraint(.width, toView: view, constant: 0.0),
            confirmSecondPhrase.constraint(.centerX, toView: view, constant: 0.0) ])
        confirmThirdPhrase.constrain([
            confirmThirdPhrase.constraint(toBottom: confirmSecondPhrase, constant: 0.0),
            confirmThirdPhrase.constraint(.width, toView: view, constant: 0.0),
            confirmThirdPhrase.constraint(.centerX, toView: view, constant: 0.0) ])
        
        addSubmitButtonConstraints(keyboardHeight: 0.0)
    }

    private func addButtonActions() {
        submit.addTarget(self, action: #selector(checkTextFields), for: .touchUpInside)
        confirmFirstPhrase.callback = { [weak self] in
            self?.confirmSecondPhrase.textField.becomeFirstResponder()
        }
        confirmSecondPhrase.callback = { [weak self] in
            self?.confirmThirdPhrase.textField.becomeFirstResponder()
        }
        if E.isIPhone4 || E.isIPhone5 {
            confirmThirdPhrase.textField.returnKeyType = .done
            confirmThirdPhrase.doneCallback = strongify(self) { myself in
                myself.checkTextFields()
            }
        }
    }
    
    private func addSubmitButtonConstraints(keyboardHeight: CGFloat) {
        submit.constrain([
            NSLayoutConstraint(item: submit, attribute: .bottom, relatedBy: .equal, toItem: bottomLayoutGuide, attribute: .top, multiplier: 1.0, constant: -C.padding[1] - keyboardHeight),
            submit.constraint(.leading, toView: view, constant: C.padding[2]),
            submit.constraint(.trailing, toView: view, constant: -C.padding[2]),
            submit.constraint(.height, constant: C.Sizes.buttonHeight) ])
        
        if E.isIPhone5 {
            if keyboardHeight == 0 {
                header.isHidden = false
                header.constrainTopCorners(sidePadding: 0, topPadding: 0)
                header.constrain([
                    header.constraint(.height, constant: 150.0) ])
            }
            else {
                header.constrainTopCorners(sidePadding: 0, topPadding: 0)
                header.constrain([
                    header.constraint(.height, constant: 80.0) ])
                header.isHidden = true
            }
        }
    }

    @objc private func checkTextFields() {
        if confirmFirstPhrase.textField.text == words[indices.0] && confirmSecondPhrase.textField.text == words[indices.1]
            && confirmThirdPhrase.textField.text == words[indices.2] {
            UserDefaults.writePaperPhraseDate = Date()
            Store.trigger(name: .didWritePaperKey)
            callback()
        } else {
            confirmFirstPhrase.validate()
            confirmSecondPhrase.validate()
            confirmThirdPhrase.validate()
            showErrorMessage(S.ConfirmPaperPhrase.error)
        }
    }

    @objc private func keyboardWillShow(notification: Notification) {
        guard let userInfo = notification.userInfo else { return }
        guard let frameValue = userInfo[UIKeyboardFrameEndUserInfoKey] as? NSValue else { return }
        self.addSubmitButtonConstraints(keyboardHeight: frameValue.cgRectValue.height)
    }
    
    @objc private func keyboardDidHide(notification: Notification) {
        self.addSubmitButtonConstraints(keyboardHeight: 0.0)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
