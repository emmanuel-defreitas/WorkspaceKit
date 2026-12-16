//
//  View+Sidebar.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import ActionKit
import Boutique
import WorkspaceUI
import SwifterSwift
import WorkspaceCore
import SwiftUI
import ViewCondition

/// The window's sidebar: a segmented control (`SegmentedPickerView`) over the section it
/// picks (`SidebarSection`).
///
/// - Tabs is the outline of the workspace on show. Pinned comes first
///   (`SidebarPinnedGroupView`), with the pinned tabs under it. Every other tab follows as
///   a section (`SidebarTabGroupView`), with its panes listed under it, laid out like
///   Rex's sidebar. Its segment counts the tabs, pinned ones included.
/// - General is empty for now.
/// - The control is only there while the workspace has panes to go to. Without any, the
///   sidebar shows General.
/// - Clicking a pane goes to it, in whichever tab it lives.
public struct SidebarView: View {
    @Environment(\.workspaceIcons) private var icons

    /// Draws the sidebar using controllers supplied in the environment.
    public init() {}

    @Environment(WorkspaceController.self) private var controller
    @Environment(WorkspacePreferences.self) private var preferences
    @Environment(\.ignoresSafeArea) private var ignoresSafeArea

    /// True while the workspace on show has a pane to list.
    private var hasOutline: Bool { controller.tabs.contains { !$0.panes.isEmpty } }

    private var section: SidebarSection { hasOutline ? preferences.sidebarSection : .general }

    public var body: some View {
        VStack(spacing: 0) {
            sidebarHeader
            if hasOutline {
                sectionPicker
                    .padding(SidebarTheme.contentInset)
            }
            switch section {
            case .general: general
            case .tabs: outline
            }
        }
        .safeAreaPadding(ignoresSafeArea ? .top : [])
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    /// The toggle beside the sections, or alone when the workspace has no panes yet.
    private var sidebarHeader: some View {
        HStack(spacing: SidebarTheme.chipTitleSpacing) {
            Button {
                WorkspaceAction.closePane.sound.play()
                preferences.$isSidebarVisible.set(false)
            } label: {
                IconView(icon: icons.resolve(.sidebarToggle), side: SidebarTheme.closeIconSide, isBold: true)
            }
            .accessibilityLabel("Hide Sidebar")
            .help("Hide Sidebar")
            .frame(width: SidebarTheme.closeButtonSide, height: SidebarTheme.closeButtonSide)
            .buttonBorderShape(.circle)
            .buttonStyle(.accessoryBar)
            .pointerStyle(.link)
            Spacer(minLength: 0)
        }
        .padding([.horizontal, .top], SidebarTheme.contentInset)
    }

    // MARK: - Sections

    private var sectionPicker: some View {
        SegmentedPickerView(
            "Sidebar Section",
            selection: preferences.$sidebarSection.binding.playing(.select),
            segments: SidebarSection.allCases.map { section in
                .init(section, title: section.title, icon: icons.resolve(section.icon), count: section == .tabs ? controller.tabs.count : nil)
            }
        )
    }

    // TODO: - Fill the General section.
    private var general: some View {
        Color.clear
            .accessibilityHidden(true)
    }

    /// The pinned tabs, then every other tab of the workspace on show with its panes.
    private var outline: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SidebarTheme.tabSpacing) {
                if !controller.pinnedTabs.isEmpty {
                    SidebarPinnedGroupView(
                        tabs: controller.pinnedTabs,
                        selectedTabID: controller.workspace.selectedTabID
                    )
                    .transition(.opacity)
                }
                ForEach(controller.unpinnedTabs) { tab in
                    SidebarTabGroupView(tab: tab, workspace: controller.workspace, isWorkspaceShowing: true)
                }
            }
            .padding([.horizontal, .bottom], SidebarTheme.contentInset)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .padding(.top, ignoresSafeArea ? SidebarTheme.contentInset : 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
