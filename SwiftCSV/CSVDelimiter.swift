//
//  CSVDelimiter.swift
//  SwiftCSV
//
//  Created by Christian Tietze on 01.07.22.
//  Copyright © 2022 SwiftCSV. All rights reserved.
//

public enum CSVDelimiter: Equatable, Sendable, ExpressibleByUnicodeScalarLiteral {

    case comma, semicolon, tab
    case character(Character)

    public init(unicodeScalarLiteral: Character) {
        self.init(rawValue: unicodeScalarLiteral)
    }

    init(rawValue: Character) {
        switch rawValue {
        case ",": self = .comma
        case ";": self = .semicolon
        case "\t": self = .tab
        default: self = .character(rawValue)
        }
    }
}

extension CSVDelimiter {

    public typealias UnicodeScalarLiteralType = Character

    public var rawValue: Character {
        switch self {
        case .comma: return ","
        case .semicolon: return ";"
        case .tab: return "\t"
        case .character(let character): return character
        }
    }
}

extension Character {
    init(_ delimiter: CSVDelimiter) {
        self = delimiter.rawValue
    }
}
