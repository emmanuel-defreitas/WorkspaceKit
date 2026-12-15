//
//  ToggleAction.swift
//  ActionKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

/// Describes the action that turns a `Bool` property on and off, and puts the description
/// in a constant beside the property.
///
/// ```swift
/// @Observable
/// final class ViewModel {
///     @ToggleAction(
///         label: "Toggle Sidebar",
///         description: "Open or close the app's left sidebar",
///         icon: [.symbol("sidebar.leading"), .symbol("sidebar.left", value: true)],
///         sound: .tap,
///         shortcut: [.key(.cmd), .key(.shift), .key(.w)]
///     )
///     var showSidebar = false
/// }
///
/// ViewModel.showSidebarAction.label                  // "Toggle Sidebar"
/// ViewModel.showSidebarAction.symbolName(isOn: true) // "sidebar.left"
/// ```
///
/// The constant is a ``ToggleActionDescriptor`` named after the property with `Action`
/// added. It's `static` and `nonisolated`, and takes the property's access level.
///
/// - Parameters:
///   - label: What the action is called in a menu, on a button, to VoiceOver or in a tip.
///   - description: A longer line for a tooltip, an accessibility hint or a tutorial.
///   - icon: One symbol, or several with the value each one stands for. In a list, the
///     first symbol without a value stands for `true` and the rest for `false`, unless
///     another symbol already claims `true`.
///   - sound: The sound to play when the action runs.
///   - shortcut: One `.key`, or several. A key written more than once makes a multi-press
///     shortcut of that many presses, and the other keys are ignored.
@attached(peer, names: suffixed(Action))
public macro ToggleAction(
    label: String,
    description: String? = nil,
    icon: ActionIconSet<Bool>? = nil,
    sound: ActionSound? = nil,
    shortcut: ActionShortcut? = nil
) = #externalMacro(module: "ActionKitMacros", type: "ToggleActionMacro")
