//
//  SeparatorCell.swift
//  breadwallet
//
//  Created by Adrian Corscadden on 2017-04-01.
//  Copyright © 2017 breadwallet LLC. All rights reserved.
//

import UIKit

class SeparatorCell : UITableViewCell {
    private let label: UILabel
    private let subLabel: UILabel
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        self.label = UILabel(font: .customMedium(size: 16.0), color: .white)
        self.label.numberOfLines = 1
        
        self.subLabel = UILabel(font: .customMedium(size: 12.0), color: .disabledWhiteText)
        self.subLabel.numberOfLines = 0
        self.subLabel.lineBreakMode = .byWordWrapping

        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(self.label)
        contentView.addSubview(self.subLabel)
        let separator = UIView()
        separator.backgroundColor = .navigationBackground
        contentView.addSubview(separator)
        contentView.backgroundColor = .clear
//        backgroundColor = .transparentCellBackground
        backgroundColor = .transparent
        selectedBackgroundView = UIView.init(color: UIColor.navigationTint.withAlphaComponent(0.7))
        label.constrain([
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: C.padding[2]),
            label.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -C.padding[2]),
            label.topAnchor.constraint(equalTo: contentView.topAnchor, constant: C.padding[2]),
            ])
        
        subLabel.constrain([
            subLabel.leadingAnchor.constraint(equalTo: label.leadingAnchor),
            subLabel.trailingAnchor.constraint(equalTo: label.trailingAnchor),
            subLabel.topAnchor.constraint(equalTo: label.bottomAnchor, constant: C.padding[1]),
            ])

        separator.constrain([
            separator.leadingAnchor.constraint(equalTo: leadingAnchor),
            separator.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            separator.trailingAnchor.constraint(equalTo: trailingAnchor),
            separator.heightAnchor.constraint(equalToConstant: 1.0),
            separator.topAnchor.constraint(equalTo: subLabel.bottomAnchor, constant: C.padding[2])
            ])
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func set(item: MenuItem) {
//        textLabel?.text = item.title
//        textLabel?.font = .customBody(size: 16.0)
//        textLabel?.textColor = .white
        label.text = item.title
        if item.isWarning {
            label.textColor = .red
        }
        else {
            label.textColor = .white
        }
        
        imageView?.image = item.icon
        imageView?.tintColor = .navigationTint
        
        if let accessoryText = item.accessoryText?() {
//            let label = UILabel(font: .customMedium(size: 16.0), color: .transparentWhiteText)
//            label.text = accessoryText
//            label.sizeToFit()
//            accessoryView = label
            subLabel.text = accessoryText
            if subLabel.text?.index(of: " ") == nil {
                subLabel.lineBreakMode = .byCharWrapping
            }
        } else {
            subLabel.isHidden = true
//            accessoryView = nil
//            accessoryType = .none
        }
    }
}
