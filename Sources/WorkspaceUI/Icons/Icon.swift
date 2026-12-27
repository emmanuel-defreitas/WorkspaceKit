//
//  Icon.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import Foundation
import SFSymbols

/// An icon a view can draw: an SF Symbol.
///
/// - An app names its icons once, as static members, and its views use those names:
///
///   ```swift
///   extension Icon {
///       static let newTab = Icon.symbol(.plusSquareOnSquare)
///   }
///
///   ButtonView("New Tab", icon: .newTab) { }
///   ```
///
/// - It is saved as one string: the symbol's name.
public nonisolated struct Icon: Hashable, Sendable {

    /// The SF Symbol's name, such as `plus`.
    public let name: String

    // MARK: - Creating

    /// An SF Symbol.
    public static func symbol(_ symbol: SFSymbol) -> Icon {
        Icon(name: symbol.title)
    }

    /// An SF Symbol by its raw name, for a name the catalog no longer carries
    /// as a member — such as the old name of a renamed symbol, used on OS
    /// releases from before the rename.
    public static func symbol(named name: String) -> Icon {
        Icon(name: name)
    }

    private init(name: String) {
        self.name = name
    }
}

// MARK: - Coding

nonisolated extension Icon: Codable {

    /// What an SF Symbol's name was led by in icons saved by earlier versions.
    private static let legacySymbolPrefix = "sf:"

    /// The keys of an icon saved by earlier versions with a menu stand-in.
    private enum LegacyCodingKeys: String, CodingKey {
        case jiggicon
        case menu
    }

    public init(from decoder: Decoder) throws {
        if let text = try? decoder.singleValueContainer().decode(String.self) {
            self.init(name: text.hasPrefix(Self.legacySymbolPrefix)
                ? String(text.dropFirst(Self.legacySymbolPrefix.count))
                : text)
            return
        }
        // An older drawn icon saved with its SF Symbol stand-in reads back as that symbol.
        let container = try decoder.container(keyedBy: LegacyCodingKeys.self)
        let name = try container.decodeIfPresent(String.self, forKey: .menu)
            ?? container.decode(String.self, forKey: .jiggicon)
        self.init(name: name)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(name)
    }
}
