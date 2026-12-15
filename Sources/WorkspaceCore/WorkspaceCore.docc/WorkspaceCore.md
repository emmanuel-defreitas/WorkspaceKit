# ``WorkspaceCore``

Model, mutate and persist workspace collections without importing an application.

## Overview

Use ``WorkspaceController/init(preferences:read:write:)`` with direct observable host read/write closures, or ``WorkspaceController/init(preferences:storage:)`` for Boutique persistence. Supply the same isolated UserDefaults suite to preferences and controller in tests. Collection writes are synchronous so they participate in the layout animation. The persisted representation retains its original keys.

## Topics

### Integration

- ``WorkspaceController``
- ``WorkspacePreferences``
- ``WorkspaceCollection``
- ``Workspace``
- ``WorkspaceTab``
- ``Pane``
- ``PaneLayout``
