//
//  NormalHeaderView.swift
//  breadwallet
//
//  Created by Adrian Corscadden on 2016-11-16.
//  Copyright © 2016 breadwallet LLC. All rights reserved.
//

import UIKit
import BRCore

class NormalHeaderView : UIView, Subscriber {
    
    // MARK: - Views
    
    var didLeftTap: (() -> Void)?
    var didRightTap: (() -> Void)?
    
    private let titleLabel = UILabel(font: .customBold(size: 18.0), color: .white)
    private var leftButton: UIButton? = nil
    private var rightButton: UIButton? = nil
    private let buttonSize: CGFloat = 44.0

    init(title: String, leftIcon: UIImage? = nil, rightIcon: UIImage? = nil) {
        self.titleLabel.text = title
        if (leftIcon != nil) {
            self.leftButton = UIButton.icon(image: leftIcon!, title: "")
            self.leftButton?.tintColor = .white
        }
        if (rightIcon != nil) {
            self.rightButton = UIButton.icon(image: rightIcon!, title: "")
            self.rightButton?.tintColor = .white
        }
        super.init(frame: CGRect())
        
        setup()
    }
    
    // MARK: Private
    
    private func setup() {
        addSubviews()
        addConstraints()
    }
    
    private func addSubviews() {
        addSubview(titleLabel)
        if (leftButton != nil) {
            addSubview(leftButton!)
            leftButton?.tap = { [weak self] in
                self?.didLeftTap?()
            }
        }
        if (rightButton != nil) {
            addSubview(rightButton!)
            rightButton?.tap = { [weak self] in
                self?.didRightTap?()
            }
        }
        
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
    }
    
    private func addConstraints() {
        titleLabel.constrain([
            titleLabel.constraint(.centerX, toView: self, constant: 0.0),
            titleLabel.constraint(.centerY, toView: self, constant: 0.0) ])
        
        if (leftButton != nil) {
            leftButton?.constrain([
                leftButton?.widthAnchor.constraint(equalToConstant: buttonSize),
                leftButton?.heightAnchor.constraint(equalToConstant: buttonSize),
                leftButton?.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: -4),
                leftButton?.centerYAnchor.constraint(equalTo: self.centerYAnchor)
                ])
        }
        
        if (rightButton != nil) {
            rightButton?.constrain([
                rightButton?.widthAnchor.constraint(equalToConstant: buttonSize),
                rightButton?.heightAnchor.constraint(equalToConstant: buttonSize),
                rightButton?.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: 4),
                rightButton?.centerYAnchor.constraint(equalTo: self.centerYAnchor)
                ])
        }
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

