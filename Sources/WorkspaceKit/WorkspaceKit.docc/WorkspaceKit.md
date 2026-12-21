# ``WorkspaceKit``

Compose tiled panes and a sidebar around host-owned workspace state.

## Overview

Install `WorkspaceController` and `WorkspacePreferences` in the environment, then render ``WorkspaceView`` with a pane content renderer (``WorkspaceView/init(paneContent:)`` or ``WorkspaceView/init(_:paneContent:)``). Add ``PaneCommands`` to the window scene and pass the route visibility flag. Icons are SF Symbols; ``WorkspaceIcons`` can replace them. TabBarKit can optionally render the toolbar; it shares the controller rather than owning a second selection.

## Topics

### Macros

- ``Paneable()``
- ``Workspace()``

### Integration

- ``WorkspaceView``
- ``PanesView``
- ``SidebarView``
- ``PaneCommands``
- ``WorkspaceIcons``
