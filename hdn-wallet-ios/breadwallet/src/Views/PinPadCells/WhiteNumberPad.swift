//
//  WhiteNumberPad.swift
//  breadwallet
//
//  Created by Adrian Corscadden on 2017-03-16.
//  Copyright © 2017 breadwallet LLC. All rights reserved.
//

import UIKit

class WhiteNumberPad : GenericPinPadCell {

    override var style: PinPadStyle {
        get { return .white }
        set {}
    }

    override func setAppearance() {
        if isHighlighted {
            backgroundColor = .secondaryShadow
            label.textColor = .darkText
        } else {
            if text == "" || text == PinPadViewController.SpecialKeys.delete.rawValue {
                backgroundColor = .whiteTint
                backgroundColor = .clear
                imageView.image = imageView.image?.withRenderingMode(.alwaysTemplate)
//                imageView.tintColor = .grayTextTint
                imageView.tintColor = .darkBackground
            } else {
                backgroundColor = .whiteTint
//                label.textColor = .grayTextTint
                label.textColor = .darkBackground
            }
        }
    }

    override func addConstraints() {
        label.constrain(toSuperviewEdges: nil)
        imageView.constrain(toSuperviewEdges: nil)
    }
}
