//
//  ToggleActionTests.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import ActionKit
import SwiftUI
import Testing

/// A model the way the app would write one, expanded by the real macro.
@MainActor
@Observable
private final class ViewModel {
    @ToggleAction(
        /// What the action is called.
        label: "Toggle Sidebar",
        description: "Open or close the app's left sidebar",
        icon: [
            .symbol("sidebar.leading"),
            .symbol("sidebar.left", value: true),
        ],
        sound: .tap,
        shortcut: [.key(.cmd), .key(.shift), .key(.w)]
    )
    var showSidebar = false

    @ToggleAction(label: "Toggle Inspector", icon: .symbol("sidebar.trailing"), shortcut: .key(.f5))
    var showInspector: Bool = false
}

/// What `@ToggleAction` gives a property once it's compiled.
@Suite struct ToggleActionTests {

    @Test func describesTheProperty() {
        let action = ViewModel.showSidebarAction

        #expect(action.id == "showSidebar")
        #expect(action.label == "Toggle Sidebar")
        #expect(action.description == "Open or close the app's left sidebar")
        #expect(action.sound == .tap)
        #expect(action.sound?.isCue == true)
        #expect(action.shortcut?.displayString == "⇧⌘W")
    }

    /// The constant is `nonisolated`, so it's read here without the main actor.
    @Test func readsFromAnyActor() async {
        let label = await Task.detached { ViewModel.showInspectorAction.label }.value
        #expect(label == "Toggle Inspector")
    }

    @Test func givesTheUnlabelledIconTheStateThatIsLeft() {
        let action = ViewModel.showSidebarAction

        #expect(action.symbolName(isOn: true) == "sidebar.left")
        #expect(action.symbolName(isOn: false) == "sidebar.leading")
    }

    @Test func drawsASingleIconInBothStates() {
        let action = ViewModel.showInspectorAction

        #expect(action.symbolName(isOn: true) == "sidebar.trailing")
        #expect(action.symbolName(isOn: false) == "sidebar.trailing")
    }

    @Test func givesTheFirstIconOnAndTheRestOff() {
        let icons: ActionIconSet<Bool> = [.symbol("a"), .symbol("b"), .symbol("c")]

        #expect(icons.resolvedForToggle.icons.map(\.value) == [true, false, false])
    }

    @Test func hasNoIconWithoutOne() {
        let action = ToggleActionDescriptor(id: "plain", label: "Plain")

        #expect(action.icon(isOn: true) == nil)
    }
}
