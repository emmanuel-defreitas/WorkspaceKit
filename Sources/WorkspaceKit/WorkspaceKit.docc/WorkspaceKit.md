# ``WorkspaceKit``

Compose tiled panes and a sidebar around host-owned workspace state.

## Overview

Install `WorkspaceController` and `WorkspacePreferences` in the environment, then render ``WorkspaceView``. Supply ``WorkspacePaneContent`` for document views. Add ``PaneCommands`` to the window scene and pass the route visibility flag. System icons work without assets; ``WorkspaceIcons/original`` preserves host-registered Jiggicons. TabBarKit can optionally render the toolbar; it shares the controller rather than owning a second selection.

## Topics

### Integration

- ``WorkspaceView``
- ``PanesView``
- ``SidebarView``
- ``PaneCommands``
- ``WorkspacePaneContent``
- ``WorkspaceIcons``
