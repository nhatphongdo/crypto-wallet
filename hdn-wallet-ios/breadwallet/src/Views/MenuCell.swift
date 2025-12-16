//
//  MenuCell.swift
//  breadwallet
//
//  Created by Ehsan Rezaie on 2018-01-31.
//  Copyright © 2018 breadwallet LLC. All rights reserved.
//

import UIKit

class MenuCell : UITableViewCell {
    
    static let cellIdentifier = "MenuCell"
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        let separator = UIImageView(image: #imageLiteral(resourceName: "menu_separator"))
        addSubview(separator)
        contentView.backgroundColor = .clear
        backgroundColor = .transparent
        selectedBackgroundView = UIView.init(color: UIColor.navigationTint.withAlphaComponent(0.7))
        separator.constrain([
            separator.leadingAnchor.constraint(equalTo: leadingAnchor),
            separator.topAnchor.constraint(equalTo: contentView.bottomAnchor),
            ])
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func set(item: MenuItem) {
        textLabel?.text = item.title
        textLabel?.font = .customBody(size: 16.0)
        textLabel?.textColor = .white
        textLabel?.sizeToFit()
        
        imageView?.image = item.icon
        imageView?.tintColor = .navigationTint
        
        if let accessoryText = item.accessoryText?() {
            let label = UILabel(font: .customMedium(size: 16.0), color: .transparentWhiteText)
            label.text = accessoryText
            label.sizeToFit()
            accessoryView = label
        } else {
            accessoryView = nil
            accessoryType = .none
        }
    }
}
