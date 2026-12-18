//
//  ButtonStyle+PanelControl.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/17/26.
//

import SwiftUI

    // Default Shape = Circle, Default Fill = AnyShapeStyle (nil -> uses role color)
extension PanelControlButtonStyle where S == Circle, F == AnyShapeStyle {
    public init(
        role: PaneControlButtonRole = .none,
        icon: Icon? = nil
    ) {
        self.init(role: role, in: Circle(), fill: nil, icon: icon)
    }

    public init<CustomFill: ShapeStyle>(
        role: PaneControlButtonRole = .none,
        fill: CustomFill,
        icon: Icon? = nil
    ) {
        self.init(role: role, in: Circle(), fill: AnyShapeStyle(fill), icon: icon)
    }
}

    // Custom Shape, Default Fill = nil (uses role color)
extension PanelControlButtonStyle where F == AnyShapeStyle {
    public init(
        role: PaneControlButtonRole = .none,
        in shape: S,
        icon: Icon? = nil
    ) {
        self.init(role: role, in: shape, fill: nil, icon: icon)
    }

    public init(
        role: PaneControlButtonRole = .none,
        in shape: S,
        fill: F,
        icon: Icon? = nil
    ) {
        // Pass as `F?` so this forwards to the designated init instead of recursing.
        self.init(role: role, in: shape, fill: fill as F?, icon: icon)
    }
}

    // String-literal ergonomics for `icon`
extension Icon: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self = .symbol(.init(title: value, releaseInfo: .init(iOS: 27.0, macOS: 27.0, tvOS: 27.0, watchOS: 27.0, visionOS: 27.0)))
    }
}

extension ButtonStyle {
        /// Default circular traffic light style with an optional role and icon override.
    public static func trafficLight(
        role: PaneControlButtonRole = .none,
        icon: Icon? = nil
    ) -> PanelControlButtonStyle<Circle, AnyShapeStyle> where Self == PanelControlButtonStyle<Circle, AnyShapeStyle> {
        PanelControlButtonStyle(role: role, icon: icon)
    }

        /// Circular traffic light style with a custom `ShapeStyle` fill (e.g., `.blue.gradient` or `Color.purple`).
    public static func trafficLight<CustomFill: ShapeStyle>(
        role: PaneControlButtonRole = .none,
        in fill: CustomFill,
        icon: Icon? = nil
    ) -> PanelControlButtonStyle<Circle, AnyShapeStyle> where Self == PanelControlButtonStyle<Circle, AnyShapeStyle> {
        PanelControlButtonStyle(role: role, in: fill, icon: icon)
    }

        /// Traffic light style with a custom `InsettableShape` (e.g., `RoundedRectangle(cornerRadius: 3)`).
    public static func trafficLight<CustomShape: InsettableShape>(
        role: PaneControlButtonRole = .none,
        in shape: CustomShape,
        icon: Icon? = nil
    ) -> PanelControlButtonStyle<CustomShape, AnyShapeStyle> where Self == PanelControlButtonStyle<CustomShape, AnyShapeStyle> {
        PanelControlButtonStyle(role: role, in: shape, icon: icon)
    }

        /// Traffic light style with both a custom `InsettableShape` and a custom `ShapeStyle` fill.
    public static func trafficLight<CustomShape: InsettableShape, CustomFill: ShapeStyle>(
        role: PaneControlButtonRole = .none,
        in shape: CustomShape,
        fill: CustomFill,
        icon: Icon? = nil
    ) -> PanelControlButtonStyle<CustomShape, AnyShapeStyle> where Self == PanelControlButtonStyle<CustomShape, AnyShapeStyle> {
        PanelControlButtonStyle(role: role, in: shape, fill: fill, icon: icon)
    }
}
