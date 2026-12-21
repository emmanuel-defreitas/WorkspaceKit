//
//  ButtonStyle+PanelControl.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/17/26.
//

import SwiftUI

// MARK: - Circle

extension PanelControlButtonStyle where ControlShape == Circle {

    /// A round light in its role's color.
    public init(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        isExpanded: Bool = false,
        icon: Icon? = nil
    ) {
        self.init(highlight, role: role, in: Circle(), fill: nil, isExpanded: isExpanded, icon: icon)
    }

    /// A round light in a fill of its own, such as `.blue.gradient`.
    public init(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        fill: Color,
        isExpanded: Bool = false,
        icon: Icon? = nil
    ) {
        self.init(highlight, role: role, in: Circle(), fill: fill, isExpanded: isExpanded, icon: icon)
    }
}

// MARK: - Custom shape

extension PanelControlButtonStyle {

    /// A light of a given shape in its role's color.
    public init(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        in shape: ControlShape,
        isExpanded: Bool = false,
        icon: Icon? = nil
    ) {
        self.init(highlight, role: role, in: shape, fill: nil, isExpanded: isExpanded, icon: icon)
    }

    /// A light of a given shape in a fill of its own.
    public init(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        in shape: ControlShape,
        fill: Color,
        isExpanded: Bool = false,
        icon: Icon? = nil
    ) {
        // Pass as `Color?` so this forwards to the designated init rather than itself.
        self.init(highlight, role: role, in: shape, fill: fill as Color?, isExpanded: isExpanded, icon: icon)
    }
}

// MARK: - `.buttonStyle(.trafficLight(...))`

extension ButtonStyle where Self == PanelControlButtonStyle<Circle> {

    /// A round traffic light in its role's color: gray for `none`, red with an X for
    /// `close`, green with arrows for `resize`. The arrows reverse while `isExpanded`.
    ///
    /// ```swift
    /// Button("Close Pane") { close() }
    ///     .buttonStyle(.trafficLight(role: .close))
    /// Button("Zoom Pane") { zoom() }
    ///     .buttonStyle(.trafficLight(.onHover, role: .resize, isExpanded: isZoomed))
    /// ```
    public static func trafficLight(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        isExpanded: Bool = false,
        icon: Icon? = nil
    ) -> Self {
        PanelControlButtonStyle(highlight, role: role, isExpanded: isExpanded, icon: icon)
    }

    /// A round traffic light in a fill of its own, such as `.blue.gradient`.
    public static func trafficLight(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        fill: Color,
        isExpanded: Bool = false,
        icon: Icon? = nil
    ) -> Self {
        PanelControlButtonStyle(highlight, role: role, fill: fill, isExpanded: isExpanded, icon: icon)
    }
}

extension ButtonStyle {

    /// A traffic light of a given shape, such as `RoundedRectangle(cornerRadius: 3)`.
    public static func trafficLight<ControlShape: InsettableShape>(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        in shape: ControlShape,
        isExpanded: Bool = false,
        icon: Icon? = nil
    ) -> Self where Self == PanelControlButtonStyle<ControlShape> {
        PanelControlButtonStyle(highlight, role: role, in: shape, isExpanded: isExpanded, icon: icon)
    }

    /// A traffic light of a given shape in a fill of its own.
    public static func trafficLight<ControlShape: InsettableShape>(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        in shape: ControlShape,
        fill: Color,
        isExpanded: Bool = false,
        icon: Icon? = nil
    ) -> Self where Self == PanelControlButtonStyle<ControlShape> {
        PanelControlButtonStyle(highlight, role: role, in: shape, fill: fill, isExpanded: isExpanded, icon: icon)
    }
}
