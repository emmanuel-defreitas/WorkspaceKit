//
//  ActionIconSet.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// The icons of one action: a single symbol, or a list with one symbol per state.
///
/// Both spellings read the same where an icon set is expected:
///
/// ```swift
/// icon: .symbol("plus")
/// icon: [.symbol("sidebar.leading"), .symbol("sidebar.left", value: true)]
/// ```
public struct ActionIconSet<Value: Hashable & Sendable>: Hashable, Sendable {
    /// The candidate symbols in resolution order.
    public let icons: [ActionIcon<Value>]

    /// Keeps the supplied symbol order for state lookup.
    public init(_ icons: [ActionIcon<Value>]) {
        self.icons = icons
    }

    /// A set of one SF Symbol.
    public static func symbol(_ name: String, value: Value? = nil) -> ActionIconSet {
        ActionIconSet([.symbol(name, value: value)])
    }

    // MARK: - Queries

    /// The icon that stands for a value: the first one given that value, or failing that
    /// the first one given none.
    public func icon(for value: Value) -> ActionIcon<Value>? {
        icons.first { $0.value == value } ?? icons.first { $0.value == nil }
    }
}

extension ActionIconSet: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: ActionIcon<Value>...) {
        self.init(elements)
    }
}
