//
//  AssetListCollectionView.swift
//  breadwallet
//
//  Created by Do Nhat Phong on 10/11/18.
//  Copyright © 2018 breadwallet LLC. All rights reserved.
//

import UIKit

class AssetListCollectionView: UICollectionViewController, Subscriber {

    var didSelectCurrency: ((CurrencyDef) -> Void)?
    var didTapAddWallet: (() -> Void)?
    var didDisplaying: ((Int) -> Void)?
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        if let layout = self.collectionView?.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.scrollDirection = .horizontal
            layout.minimumInteritemSpacing = 0
            layout.minimumLineSpacing = 0
            layout.itemSize = CGSize(width: (self.collectionView?.frame.size.width)!, height: (self.collectionView?.frame.size.height)!)
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        collectionView?.backgroundColor = .darkBackground
        collectionView!.register(HomeScreenCell.self, forCellWithReuseIdentifier: HomeScreenCell.cellIdentifier)
        collectionView?.isPagingEnabled = true
        collectionView?.showsHorizontalScrollIndicator = false
        
        setupSubscriptions()
        reload()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        collectionView?.visibleCells.forEach {
            if let cell = $0 as? HomeScreenCell {
                cell.refreshAnimations()
            }
        }
    }
    
    private func setupSubscriptions() {
        Store.lazySubscribe(self, selector: {
            var result = false
            let oldState = $0
            let newState = $1
            $0.displayCurrencies.forEach { currency in
                if oldState[currency]?.balance != newState[currency]?.balance
                    || oldState[currency]?.currentRate?.rate != newState[currency]?.currentRate?.rate
                    || oldState[currency]?.maxDigits != newState[currency]?.maxDigits {
                    result = true
                }
            }
            return result
        }, callback: { _ in
            self.collectionView?.reloadData()
        })
        
        Store.lazySubscribe(self, selector: {
            $0.displayCurrencies.map { $0.code } != $1.displayCurrencies.map { $0.code }
        }, callback: { _ in
            self.collectionView?.reloadData()
        })
    }
    
    func reload() {
        collectionView?.reloadData()
    }

    // MARK: UICollectionViewDataSource

    override func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }

    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return Store.state.displayCurrencies.count
    }

    override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let currency = Store.state.displayCurrencies[indexPath.row]
        let viewModel = AssetListViewModel(currency: currency)
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: HomeScreenCell.cellIdentifier, for: indexPath) as! HomeScreenCell
        cell.set(viewModel: viewModel)
        return cell
    }

    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        didSelectCurrency?(Store.state.displayCurrencies[indexPath.row])
    }
    
    override func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if let indexPath = collectionView?.indexPathsForVisibleItems.first {
            didDisplaying?(indexPath.row)
        }
    }
    
}
