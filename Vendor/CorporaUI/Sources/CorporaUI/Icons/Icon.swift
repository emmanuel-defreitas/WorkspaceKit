//
//  Icon.swift
//  CorporaUI
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import Foundation
import SFSymbols

/// An icon a view can draw: a [Jiggicons](https://jiggicons.com) drawing, or an SF Symbol.
///
/// - An app names its icons once, as static members, and its views use those names:
///
///   ```swift
///   extension Icon {
///       static let newTab = Icon.jiggicon("tab-add", menu: .plusSquareOnSquare)
///       static let share = Icon.symbol(.squareAndArrowUp)
///   }
///
///   ButtonView("New Tab", icon: .newTab) { }
///   ```
///
/// - A menu only draws system symbols. So a Jiggicon can name the SF Symbol that stands in
///   for it there (``symbolName``).
/// - Two icons are equal when they draw the same thing: the stand-in doesn't count.
/// - It is saved as one string, the Jiggicons id or `sf:` and the symbol's name. A
///   Jiggicon with a stand-in is saved with both.
public nonisolated struct Icon: Hashable, Sendable {

    /// What draws the icon.
    public enum Kind: String, Hashable, Codable, Sendable {
        case jiggicon
        case symbol
    }

    public let kind: Kind

    /// The Jiggicons id, such as `panel-left`, or the SF Symbol's name, such as `plus`.
    public let name: String

    /// The SF Symbol that stands in for a Jiggicon where only system symbols are drawn.
    public let menuSymbolName: String?

    // MARK: - Creating

    /// A Jiggicons drawing.
    ///
    /// - Parameters:
    ///   - id: The Jiggicons id, such as `panel-left`.
    ///   - symbol: The SF Symbol drawn in its place in a menu.
    public static func jiggicon(_ id: String, menu symbol: SFSymbol? = nil) -> Icon {
        Icon(kind: .jiggicon, name: id, menuSymbolName: symbol?.title)
    }

    /// An SF Symbol.
    public static func symbol(_ symbol: SFSymbol) -> Icon {
        Icon(kind: .symbol, name: symbol.title, menuSymbolName: nil)
    }

    private init(kind: Kind, name: String, menuSymbolName: String?) {
        self.kind = kind
        self.name = name
        self.menuSymbolName = menuSymbolName
    }

    // MARK: - Queries

    /// The name of the SF Symbol to draw where only system symbols are: the icon itself
    /// when it is one, its stand-in otherwise. `nil` for a Jiggicon without a stand-in.
    public var symbolName: String? {
        kind == .symbol ? name : menuSymbolName
    }

    // MARK: - Equality

    public static func == (lhs: Icon, rhs: Icon) -> Bool {
        lhs.kind == rhs.kind && lhs.name == rhs.name
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(kind)
        hasher.combine(name)
    }
}

// MARK: - Coding

nonisolated extension Icon: Codable {

    /// What an SF Symbol's name is led by in a saved icon.
    private static let symbolPrefix = "sf:"

    private enum CodingKeys: String, CodingKey {
        case jiggicon
        case menu
    }

    public init(from decoder: Decoder) throws {
        if let text = try? decoder.singleValueContainer().decode(String.self) {
            if text.hasPrefix(Self.symbolPrefix) {
                self.init(kind: .symbol, name: String(text.dropFirst(Self.symbolPrefix.count)), menuSymbolName: nil)
            } else {
                self.init(kind: .jiggicon, name: text, menuSymbolName: nil)
            }
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            kind: .jiggicon,
            name: try container.decode(String.self, forKey: .jiggicon),
            menuSymbolName: try container.decodeIfPresent(String.self, forKey: .menu)
        )
    }

    public func encode(to encoder: Encoder) throws {
        switch (kind, menuSymbolName) {
        case (.symbol, _):
            var container = encoder.singleValueContainer()
            try container.encode(Self.symbolPrefix + name)
        case (.jiggicon, nil):
            var container = encoder.singleValueContainer()
            try container.encode(name)
        case (.jiggicon, let menu?):
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(name, forKey: .jiggicon)
            try container.encode(menu, forKey: .menu)
        }
    }
}
