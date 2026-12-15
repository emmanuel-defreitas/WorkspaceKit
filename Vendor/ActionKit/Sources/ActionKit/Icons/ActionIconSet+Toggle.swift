//
//  ActionIconSet+Toggle.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// How a toggle's icons take their defaults.
extension ActionIconSet where Value == Bool {

    /// The set with every icon standing for `true` or `false`.
    ///
    /// - A single icon is left alone, so one without a value is drawn in both states.
    /// - An icon given a value keeps it.
    /// - Of the icons without one, the first stands for `true` and the rest for `false`.
    ///   When an icon was already given `true`, they all stand for `false`.
    public var resolvedForToggle: ActionIconSet {
        guard icons.count > 1 else { return self }

        var isOnTaken = icons.contains { $0.value == true }
        return ActionIconSet(icons.map { icon in
            guard icon.value == nil else { return icon }
            defer { isOnTaken = true }
            return .symbol(icon.name, value: !isOnTaken)
        })
    }
}
