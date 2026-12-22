# ``WorkspaceCore``

Manage workspaces, tabs, pane layout, selection and persistence as Swift values.

## Overview

Use ``WorkspaceController`` to coordinate a window. Its ``WorkspaceCollection`` contains workspaces, each workspace owns its tabs, and each tab holds a binary split tree and a flat list of panes. Host documents remain separate from these Codable layout values.

## Topics

### Integration guides

- <doc:Storage>
- <doc:Navigation>
- <doc:Layout>

### State and preferences

- ``WorkspaceController``
- ``WorkspacePreferences``
- ``WorkspaceCollection``
- ``Workspace``
- ``WorkspaceTab``
- ``WorkspaceAction``
- ``PaneMotion``
- ``PaneHeaderVisibility``
- ``SidebarStore``
- ``SidebarSection``

### Content and identity

- ``Pane``
- ``PanePlace``
- ``PaneKind``
- ``PaneKindRegistry``
- ``PaneContext``

### Geometry and interaction

- ``FixedPanes``
- ``PaneLayout``
- ``PaneLayoutRegion``
- ``PaneGeometry``
- ``PaneSplit``
- ``PaneSplitPlacement``
- ``PaneAxis``
- ``PaneEdge``
- ``PaneDrag``
- ``PaneDropTarget``
- ``PaneDropZone``

### SwiftUI integration

- ``PaneTheme``
- ``SidebarTheme``
- ``AnyButtonStyle``
