//
//  MenuViewController.swift
//  breadwallet
//
//  Created by Adrian Corscadden on 2017-03-30.
//  Copyright © 2017 breadwallet LLC. All rights reserved.
//

import UIKit

class MenuViewController : UITableViewController {
    
    init(items: [MenuItem], title: String, isMenu: Bool = false) {
        self.items = items
        self.isMenu = isMenu
        super.init(style: .plain)
        self.title = title
    }

    private let items: [MenuItem]
    private let isMenu: Bool

    override func viewDidLoad() {
        if isMenu {
            tableView.register(MenuCell.self, forCellReuseIdentifier: MenuCell.cellIdentifier)
        }
        else {
            tableView.register(SeparatorCell.self, forCellReuseIdentifier: MenuCell.cellIdentifier)
        }
        tableView.tableFooterView = UIView()
        tableView.separatorStyle = .none
        tableView.backgroundColor = .darkBackground
        tableView.rowHeight = UITableViewAutomaticDimension
        tableView.estimatedRowHeight = 48

        navigationItem.backBarButtonItem = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)
        
        if isMenu {
            parent?.view.subviews.forEach({ (view) in
                if view.tag == 998 {
                    view.isHidden = true
                }
                else if (view.tag == 999) {
                    view.isHidden = false
                }
            })
            let background = UIImageView(image: #imageLiteral(resourceName: "menu_bg"))
            background.tag = 999
            parent?.view.addSubview(background)
            background.constrain([
                background.centerYAnchor.constraint(equalTo: (parent?.view.centerYAnchor)!),
                background.trailingAnchor.constraint(equalTo: (parent?.view.trailingAnchor)!)
                ])
            
            let circleLabel = UILabel(font: .customBold(size: 16), color: .white)
            let maskLayer = CAShapeLayer()
            maskLayer.path = UIBezierPath(ovalIn: CGRect(x: 0, y: 0, width: 20, height: 20)).cgPath
            circleLabel.layer.mask = maskLayer
            circleLabel.backgroundColor = E.isTestnet ? UIColor.orange : UIColor.green
            circleLabel.tag = 999 //998
            
            let networkLabel = UILabel(font: .customBold(size: 16), color: .white)
            networkLabel.text = "You are running on " + (E.isTestnet ? "Testnet" : "Mainnet")
            networkLabel.tag = 999 //998
            parent?.view.addSubview(circleLabel)
            parent?.view.addSubview(networkLabel)
            circleLabel.constrain([
                circleLabel.leadingAnchor.constraint(equalTo: (parent?.view.leadingAnchor)!, constant: C.padding[2]),
                circleLabel.centerYAnchor.constraint(equalTo: networkLabel.centerYAnchor),
                circleLabel.widthAnchor.constraint(equalToConstant: 20),
                circleLabel.heightAnchor.constraint(equalToConstant: 20),
                ])
            networkLabel.constrain([
                networkLabel.leadingAnchor.constraint(equalTo: circleLabel.trailingAnchor, constant: C.padding[1]),
                networkLabel.trailingAnchor.constraint(equalTo: (parent?.view.trailingAnchor)!, constant: -C.padding[2]),
                networkLabel.bottomAnchor.constraint(equalTo: (parent?.view.bottomAnchor)!, constant: -C.padding[2]),
                ])
        }
        else {
            parent?.view.subviews.forEach({ (view) in
                if view.tag == 999 {
                    view.isHidden = true
                }
                else if (view.tag == 998 && self.items[0].title == S.UpdatePin.updateTitle) {
                    view.isHidden = false
                }
            })
            
            let versionLabel = UILabel(font: .customBold(size: 14), color: .white)
            if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String, let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
                versionLabel.text = "Version " + version
            }
            versionLabel.tag = 998
            parent?.view.addSubview(versionLabel)
            versionLabel.constrain([
                versionLabel.trailingAnchor.constraint(equalTo: (parent?.view.trailingAnchor)!, constant: -C.padding[2]),
                versionLabel.bottomAnchor.constraint(equalTo: (parent?.view.bottomAnchor)!, constant: -C.padding[2]),
                ])
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        parent?.view.subviews.forEach({ (view) in
            if view.tag == 999 {
                view.isHidden = !isMenu
            }
            else if (view.tag == 998) {
                view.isHidden = isMenu || self.items[0].title != S.UpdatePin.updateTitle
            }
        })
        
        tableView.reloadData()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        parent?.view.subviews.forEach({ (view) in
            if view.tag == 999 || view.tag == 998 {
                view.isHidden = true
            }
        })
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if isMenu {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: MenuCell.cellIdentifier, for: indexPath) as? MenuCell else { return UITableViewCell() }
            cell.set(item: items[indexPath.row])
            return cell
        }
        else {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: MenuCell.cellIdentifier, for: indexPath) as? SeparatorCell else { return UITableViewCell() }
            cell.set(item: items[indexPath.row])
            return cell
        }
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        items[indexPath.row].callback()
        tableView.deselectRow(at: indexPath, animated: true)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
