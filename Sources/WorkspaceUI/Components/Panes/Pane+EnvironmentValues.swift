//
//  Pane+EnvironmentValues.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/19/26.
//

import SwiftUI

extension EnvironmentValues {

    @Entry
    public var canSplit: Bool = false

    @Entry
    public var canResize: Bool = false

    @Entry
    public var isZoomed: Bool = false

    @Entry
    public var canZoom: Bool = false

    @Entry
    public var isDragging: Bool = false
}
