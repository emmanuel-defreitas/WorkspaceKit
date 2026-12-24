//
//  TrafficLightGroupHoveredKey.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/17/26.
//
import SwiftUI

// 3. Environment key so any container can broadcast hover state to all child buttons
private struct PanelControlHoveredKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

extension EnvironmentValues {
    var isPanelControlGroupHovered: Bool {
        get { self[PanelControlHoveredKey.self] }
        set { self[PanelControlHoveredKey.self] = newValue }
    }
}
