//
//  RailButton+View.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/1/26.
//

import SFSymbols
import SwiftUI

/// One button of the navigation rail: an icon, with its name under it when labels are shown.
///
/// ```swift
/// RailButtonView(icon: .symbol(.house), title: "Home", isSelected: true) { show(.home) }
/// ```
///
/// - On its own the icon sits in a circle. With its label the button is a rounded square,
///   and so is its glass.
/// - The selected button's icon and name take the accent color, and its icon is drawn
///   solid. The others are dimmed.
/// - It plays no sound: moving between the app's areas is quiet.
/// - Without its label, the title is the button's tooltip and its name to VoiceOver.
public struct RailButtonView: View {
    /// The symbol identifying the destination.
    public let icon: Icon
    /// The button's name: under the icon when labels are shown, its tooltip otherwise.
    public let title: String
    /// Draws the title under the icon.
    public var showsLabel = false
    /// True for the button of what is on screen.
    public var isSelected = false
    /// Selects the destination when the user presses the button.
    public let action: () -> Void

    /// Creates a navigation destination that can collapse to its icon.
    ///
    /// - Parameters:
    ///   - icon: The button's icon.
    ///   - title: The button's name: under the icon when labels are shown, its tooltip otherwise.
    ///   - showsLabel: Draws the title under the icon.
    ///   - isSelected: True for the button of what is on screen.
    ///   - action: What to do when the button is pressed.
    public init(
        icon: Icon,
        title: String,
        showsLabel: Bool = false,
        isSelected: Bool = false,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.title = title
        self.showsLabel = showsLabel
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        ButtonView(
            icon: icon,
            label: title,
            style: showsLabel ? .vertical : .iconOnly,
            variant: .ghost,
            size: .large,
            tint: isSelected ? .accentColor : nil,
            sound: nil,
            action: action
        )
        .opacity(isSelected ? 1 : RailTheme.inactiveOpacity)
        .symbolVariant(isSelected ? .fill : .none)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Preview

#Preview {
    HStack(alignment: .top, spacing: 24) {
        ForEach([false, true], id: \.self) { showsLabel in
            VStack(spacing: RailTheme.buttonSpacing) {
                RailButtonView(icon: .symbol(.house), title: "Home", showsLabel: showsLabel, isSelected: true) {}
                RailButtonView(icon: .symbol(.folder), title: "Files", showsLabel: showsLabel) {}
                RailButtonView(icon: .symbol(.gearshape), title: "Settings", showsLabel: showsLabel) {}
            }
        }
    }
    .padding()
}
