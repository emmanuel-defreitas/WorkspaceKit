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
        icon: Icon? = nil
    ) {
        self.init(highlight, role: role, in: Circle(), fill: nil, icon: icon)
    }

    /// A round light in a fill of its own, such as `.blue.gradient`.
    public init(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        fill: Color,
        icon: Icon? = nil
    ) {
        self.init(highlight, role: role, in: Circle(), fill: fill, icon: icon)
    }
}

// MARK: - Custom shape

extension PanelControlButtonStyle {

    /// A light of a given shape in its role's color.
    public init(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        in shape: ControlShape,
        icon: Icon? = nil
    ) {
        self.init(highlight, role: role, in: shape, fill: nil, icon: icon)
    }

    /// A light of a given shape in a fill of its own.
    public init(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        in shape: ControlShape,
        fill: Color,
        icon: Icon? = nil
    ) {
        // Pass as `Color?` so this forwards to the designated init rather than itself.
        self.init(highlight, role: role, in: shape, fill: fill as Color?, icon: icon)
    }
}

// MARK: - `.buttonStyle(.trafficLight(...))`

extension ButtonStyle where Self == PanelControlButtonStyle<Circle> {

    /// A round traffic light in its role's color: gray for `none`, red with an X for
    /// `close`, green with arrows for `resize`. The arrows reverse for `.resize(true)`.
    ///
    /// ```swift
    /// Button("Close Pane") { close() }
    ///     .buttonStyle(.trafficLight(role: .close))
    /// Button("Zoom Pane") { zoom() }
    ///     .buttonStyle(.trafficLight(.onHover, role: .resize(isZoomed)))
    /// ```
    public static func trafficLight(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        icon: Icon? = nil
    ) -> Self {
        PanelControlButtonStyle(highlight, role: role, icon: icon)
    }


    /// A round traffic light in a fill of its own, such as `.blue.gradient`.
    public static func trafficLight(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        fill: Color,
        icon: Icon? = nil
    ) -> Self {
        PanelControlButtonStyle(highlight, role: role, fill: fill, icon: icon)
    }
}

extension ButtonStyle {

    /// A traffic light of a given shape, such as `RoundedRectangle(cornerRadius: 3)`.
    public static func trafficLight<ControlShape: InsettableShape>(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        in shape: ControlShape,
        icon: Icon? = nil
    ) -> Self where Self == PanelControlButtonStyle<ControlShape> {
        PanelControlButtonStyle(highlight, role: role, in: shape, icon: icon)
    }

    /// A traffic light of a given shape in a fill of its own.
    public static func trafficLight<ControlShape: InsettableShape>(
        _ highlight: PaneControlHighlight = .always,
        role: PaneControlButtonRole = .none,
        in shape: ControlShape,
        fill: Color,
        icon: Icon? = nil
    ) -> Self where Self == PanelControlButtonStyle<ControlShape> {
        PanelControlButtonStyle(highlight, role: role, in: shape, fill: fill, icon: icon)
    }
}
