//
//  ActionIcon.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// One symbol an action is drawn with, and the value of the action's state it stands for.
///
/// `Value` is the type of that state. A toggle's is `Bool`, so its icons take `true`,
/// `false` or nothing.
public struct ActionIcon<Value: Hashable & Sendable>: Hashable, Sendable {
    /// The SF Symbol name, such as `sidebar.leading`.
    public let name: String
    /// The state the symbol stands for. `nil` leaves it to the icon's place in its set.
    public let value: Value?

    /// Associates a symbol name with a state, or uses it as the fallback when the value is nil.
    public init(name: String, value: Value? = nil) {
        self.name = name
        self.value = value
    }

    /// An SF Symbol, with the state it stands for.
    public static func symbol(_ name: String, value: Value? = nil) -> ActionIcon {
        ActionIcon(name: name, value: value)
    }
}
