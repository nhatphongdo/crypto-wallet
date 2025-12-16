//
//  Currency.swift
//  breadwallet
//
//  Created by Ehsan Rezaie on 2018-01-10.
//  Copyright © 2018 breadwallet LLC. All rights reserved.
//

import Foundation
import BRCore
import UIKit

// MARK: - Protocols

/// Represents common properties of cryptocurrency types
public protocol CurrencyDef {
    /// Ticker code -- assumed to be unique
    var code: String { get }
    /// Primary unit symbol
    var symbol: String { get }
    var name: String { get }
    /// The common unit used for fiat exchange rate and amount display
    var commonUnit: CurrencyUnit { get }
    /// Primary + secondary color
    var colors: (UIColor, UIColor) { get }
    /// URL scheme for payment requests
    var urlSchemes: [String]? { get }
    /// Returns true if the currency ticker codes match
    func matches(_ other: CurrencyDef) -> Bool
    /// Checks address validity in currency-specific format
    func isValidAddress(_ address: String) -> Bool
    /// Returns a URI with the given address
    func addressURI(_ address: String) -> String?
    
    /// Returns the unit associated with the number of decimals
    func unit(forDecimals decimals: Int) -> CurrencyUnit?
    /// Returns the abbreviated name for given unit
    func name(forUnit unit: CurrencyUnit) -> String
    /// Returns the abbreviated unit name for given decimals
    func unitName(forDecimals decimals: Int) -> String
    /// Returns the symbol for given unit or its name if no symbol defined
    func symbol(forUnit unit: CurrencyUnit) -> String
}

public extension CurrencyDef {
    var urlSchemes: [String]? {
        return nil
    }
    
    func matches(_ other: CurrencyDef) -> Bool {
        return self.code == other.code
    }
    
    func addressURI(_ address: String) -> String? {
        guard let schemes = urlSchemes, schemes.count > 0, isValidAddress(address) else { return nil }
        return "\(schemes[0]):\(address)"
    }
    
    func unit(forDecimals decimals: Int) -> CurrencyUnit? {
        return TokenUnit(decimals: decimals, name: code)
    }
    
    func name(forUnit unit: CurrencyUnit) -> String {
        if unit.decimals == commonUnit.decimals {
            return code.uppercased()
        } else {
            return unit.name
        }
    }

    func symbol(forUnit unit: CurrencyUnit) -> String {
        if unit.decimals == commonUnit.decimals {
            return symbol
        } else {
            return name(forUnit: unit)
        }
    }
    
    func unitName(forDecimals decimals: Int) -> String {
        guard let unit = unit(forDecimals: decimals) else { return "" }
        return name(forUnit: unit)
    }
}

// MARK: - Units

/// Represents the unit of account for a token
public protocol CurrencyUnit {
    /// Base unit (e.g. Satoshis) multiplier, as a power of 10
    var decimals: Int { get }
    var name: String { get }
}

public extension CurrencyUnit where Self: RawRepresentable, Self.RawValue == Int {
    var decimals: Int { return rawValue }
    var name: String { return String(describing: self) }
}

/// A generic token unit with variable decimals
public struct TokenUnit: CurrencyUnit {
    public var decimals: Int
    public var name: String
}

/// MARK: - Currency Definitions

/// Bitcoin-compatible currency type
public class Bitcoin: CurrencyDef {
    
    public enum Units: Int, CurrencyUnit {
        case satoshi = 0
        case bit = 2
        case millibitcoin = 5
        case bitcoin = 8 // 1 Satoshi = 1e-8 BTC
    }
    
    public let name: String
    public let code: String
    public let symbol: String
    public let colors: (UIColor, UIColor)
    let dbPath: String
    let forkId: Int
    public let urlSchemes: [String]?
    
    public init(name: String, code: String, symbol: String, colors: (UIColor, UIColor), dbPath: String, forkId: Int, urlSchemes: [String]?) {
        self.name = name
        self.code = code
        self.symbol = symbol
        self.colors = colors
        self.dbPath = dbPath
        self.forkId = forkId
        self.urlSchemes = urlSchemes
    }
    
    public var commonUnit: CurrencyUnit {
        return Units.bitcoin
    }
    
    public func isValidAddress(_ address: String) -> Bool {
        if self.matches(Currencies.bch) {
            return address.isValidBCHAddress
        } else {
            return address.isValidAddress
        }
    }
    
    public func addressURI(_ address: String) -> String? {
        guard let schemes = urlSchemes, isValidAddress(address) else { return nil }
        if self.matches(Currencies.bch) {
            return address
        } else {
            return "\(schemes[0]):\(address)"
        }
    }
    
    public func unit(forDecimals decimals: Int) -> CurrencyUnit? {
        return Units(rawValue: decimals)
    }
    
    public func name(forUnit unit: CurrencyUnit) -> String {
        guard let unit = unit as? Units else { return "" }
        switch unit {
        case .satoshi:
            return "sat"
        case .bit:
            return (self.code == Currencies.btc.code) ? "bits" : "μ\(code.uppercased())"
        case .millibitcoin:
            return "m\(code.uppercased())"
        case .bitcoin:
            return code.uppercased()
        }
    }
    
    public func symbol(forUnit unit: CurrencyUnit) -> String {
        guard let unit = unit as? Units else { return "" }
        switch unit {
        case .bit:
            return S.Symbols.bits
        case .millibitcoin:
            return "m\(symbol)"
        case .bitcoin:
            return symbol
        default:
            return name(forUnit: unit)
        }
    }
}

/// Ethereum-compatible currency type
public class Ethereum: CurrencyDef {
    
    enum Units: Int, CurrencyUnit {
        case wei = 0
        case kwei = 3
        case mwei = 6
        case gwei = 9
        case micro = 12
        case milli = 15
        case eth = 18 // 1 Wei = 1e-18 ETH
    }
    
    public let name: String
    public let code: String
    public let symbol: String
    public let colors: (UIColor, UIColor)
    public let urlSchemes: [String]?
    
    public init(name: String, code: String, symbol: String, colors: (UIColor, UIColor), urlSchemes: [String]?) {
        self.name = name
        self.code = code
        self.symbol = symbol
        self.colors = colors
        self.urlSchemes = urlSchemes
    }
    
    public var commonUnit: CurrencyUnit {
        return Units.eth
    }
    
    public func isValidAddress(_ address: String) -> Bool {
        return address.isValidEthAddress
    }
    
    public func unit(forDecimals decimals: Int) -> CurrencyUnit? {
        return Units(rawValue: decimals)
    }
}

/// Ethereum ERC20 token currency type
public class ERC20Token: CurrencyDef {
    public let name: String
    public let code: String
    public let symbol: String
    public let colors: (UIColor, UIColor)
    
    /// token contract address
    public let address: String
    public let abi: String
    public let decimals: Int
    
    public init(name: String, code: String, symbol: String, colors: (UIColor, UIColor), address: String, abi: String, decimals: Int) {
        self.name = name
        self.code = code
        self.symbol = symbol
        self.colors = colors
        self.address = address
        self.abi = abi
        self.decimals = decimals
    }
    
    public var commonUnit: CurrencyUnit {
        return TokenUnit(decimals: decimals, name: code)
    }
    
    public func isValidAddress(_ address: String) -> Bool {
        return address.isValidEthAddress
    }
    
    public var urlSchemes: [String]? {
        return Currencies.eth.urlSchemes
    }
}

extension ERC20Token {
    convenience init(tokenData: StoredTokenData) {
        self.init(name: tokenData.name,
                   code: tokenData.code,
                   symbol: tokenData.code,
                   colors: (UIColor.fromHex(tokenData.colors[0]), UIColor.fromHex(tokenData.colors[1])),
                   address: tokenData.address,
                   abi: ERC20Token.standardAbi,
                   decimals: Int(tokenData.decimal) ?? 18)
    }
}

// MARK: Instances

public struct Currencies {
    static let btc = Bitcoin(name: "Bitcoin",
                             code: "BTC",
                             symbol: S.Symbols.btc,
                             colors: (UIColor.fromHex("30BD1C"), UIColor.fromHex("0d4c04")),
                             dbPath: "BreadWallet.sqlite",
                             forkId: 0,
                             urlSchemes: ["bitcoin"])
    static let bch = Bitcoin(name: "Bitcoin Cash",
                             code: "BCH",
                             symbol: S.Symbols.btc,
                             colors: (UIColor.fromHex("FF8C00"), UIColor.fromHex("D62828")),
                             dbPath: "BreadWallet-bch.sqlite",
                             forkId: 0x40,
                             urlSchemes: E.isTestnet ? ["bchtest", "bitcoincash"] :  ["bitcoincash"])
    static let eth = Ethereum(name: "Ethereum",
                              code: "ETH",
                              symbol: S.Symbols.eth,
                              colors: (UIColor.fromHex("FF8C00"), UIColor.fromHex("D62828")),
                              urlSchemes: ["ethereum", "ether"])
//    static let brd = ERC20Token(name: "BRD",
//                                code: "BRD",
//                                symbol: "🍞",
//                                colors: (UIColor.fromHex("ff5193"), UIColor.fromHex("f9a43a")),
//                                address: E.isTestnet ? "0x7108ca7c4718efa810457f228305c9c71390931a" :  "0x558ec3152e2eb2174905cd19aea4e34a23de9ad6",
//                                abi: ERC20Token.standardAbi,
//                                decimals: 18)
    static let hdn = ERC20Token(name: "Haladinar",
                                code: "HDN",
                                symbol: "HDN",
                                colors: (UIColor.fromHex("1ABABC"), UIColor.fromHex("003049")),
                                address: E.isTestnet ? "0x48881da3CF2a49cF4Be16A1806A599d93fC26b37" :  "0xfe73a07fa11ba0a8480159f405d35d0b55f826e8",
                                abi: ERC20Token.standardAbi,
                                decimals: 18)
}
