//
//  CurrentListTableViewController.swift
//  breadwallet
//
//  Created by Chang's Macbook on 10/28/18.
//  Copyright © 2018 breadwallet LLC. All rights reserved.
//

import UIKit

class CurrentListTableViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    init(backgroundColor: UIColor) {
        self.backgroundColor = backgroundColor
        self.rates = Currencies.btc.state?.rates.filter { $0.code != Currencies.bch.code } ?? [Rate]()
        super.init(nibName: nil, bundle: nil)
        if self.rates.count > 0 {
            // ETH
            guard let ethBtcRate = Currencies.eth.state?.rates.first(where: { (rate) -> Bool in
                rate.code.lowercased() == "btc"
            }) else { return }
            self.rates.insert(Rate(code: "ETH", name: "Ethereum", rate: 1.0 / ethBtcRate.rate, reciprocalCode: "BTC"), at: 1)
            
            // HDN
            guard let usdBtcRate = Currencies.btc.state?.rates.first(where: { (rate) -> Bool in
                rate.code.lowercased() == "usd"
            }) else { return }
            self.rates.insert(Rate(code: "HDN", name: "Haladinar", rate: usdBtcRate.rate / 0.2, reciprocalCode: "BTC"), at: 2)
        }
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    var didSelectCurrency: ((Rate) -> Void)?
    
    private let backgroundColor: UIColor
    private let itemHeight: CGFloat = 30.0
    private var rates: [Rate] = [] {
        didSet {
            tableView.reloadData()
        }
    }
    var selectedIndex: Int = -1 {
        didSet {
            let paths: [IndexPath] = [IndexPath(row: oldValue, section: 0), IndexPath(row: selectedIndex, section: 0)]
            tableView.beginUpdates()
            tableView.reloadRows(at: paths, with: .automatic)
            tableView.endUpdates()
            tableView.scrollToRow(at: IndexPath(row: selectedIndex, section: 0), at: .middle, animated: true)
        }
    }
    private let tableView = UITableView(frame: .zero, style: .plain)
    
    var selectedRate: Rate? {
        return selectedIndex >= 0 && selectedIndex < rates.count ? rates[selectedIndex] : nil
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "currencyCell")
        tableView.delegate = self
        tableView.dataSource = self

        let upButton = UIButton.image(image: #imageLiteral(resourceName: "up_arrow"), accessibilityLabel: "Up")
        let downButton = UIButton.image(image: #imageLiteral(resourceName: "down_arrow"), accessibilityLabel: "Down")
        view.addSubview(tableView)
        view.addSubview(upButton)
        view.addSubview(downButton)
        
        view.backgroundColor = backgroundColor
        view.layer.cornerRadius = 6.0
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.rowHeight = itemHeight
        tableView.indicatorStyle = .white
        
        upButton.constrain([
            upButton.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            upButton.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            upButton.topAnchor.constraint(equalTo: view.topAnchor)
            ])
        
        tableView.constrain([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: upButton.bottomAnchor),
            tableView.bottomAnchor.constraint(equalTo: downButton.topAnchor),
            ])
        
        downButton.constrain([
            downButton.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            downButton.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            downButton.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
        
        tableView.reloadData()
        
        upButton.tap = { [weak self] in
            guard let rows = self?.tableView.indexPathsForVisibleRows else { return }
            let newRow = max(0, (rows.first?.row)! - 3)
            self?.tableView.scrollToRow(at: IndexPath(row: newRow, section: 0), at: .top, animated: true)
        }
        
        downButton.tap = { [weak self] in
            guard let rows = self?.tableView.indexPathsForVisibleRows else { return }
            let newRow = min((self?.rates.count)! - 1, (rows.first?.row)! + 3)
            self?.tableView.scrollToRow(at: IndexPath(row: newRow, section: 0), at: .top, animated: true)
        }
    }

    // MARK: - Table view data source

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return rates.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "currencyCell", for: indexPath)
        let rate = rates[indexPath.row]
        cell.backgroundColor = selectedIndex == indexPath.row ? .white : .clear
        cell.textLabel?.text = "\(rate.code)"
        cell.textLabel?.font = UIFont.customBody(size: 14.0)
        cell.textLabel?.textColor = selectedIndex == indexPath.row ? .red : .white
        cell.textLabel?.textAlignment = .center

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedIndex = indexPath.row
        didSelectCurrency?(rates[selectedIndex])
    }
}
