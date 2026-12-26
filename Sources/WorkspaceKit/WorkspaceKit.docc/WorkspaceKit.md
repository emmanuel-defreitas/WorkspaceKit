# ``WorkspaceKit``

Give documents, web pages, and tools their own resizable panes in a SwiftUI window.

## Overview

![A stylized workspace window with tiled panes, a pane lifted mid-drag toward a drop preview, and a minimized pane bar.](banner)

Start with <doc:FirstWindow> to build a working macOS app. For the example in the video, open <doc:LunarAtlas>. The window hosts an editable journal on the left and a photo viewer and web page on the right.

@Video(source: "panes.mp4", alt: "Focus the Earthrise photograph, zoom it to fill the tab, then restore the journal and mission guide.")

Your app owns the documents. WorkspaceKit renders them, handles gestures and routes commands to a WorkspaceCore controller. WorkspaceUI supplies standalone controls and ActionKit describes commands, shortcuts and sounds. Each product has its own reference in the package index.

## Topics

### Build a workspace

- <doc:FirstWindow>
- <doc:LunarAtlas>
- <doc:ContentAndMacros>
- <doc:PaneInteractions>
- <doc:PaneLights>
- <doc:Composition>

### Window and navigation

- ``WorkspaceView``
- ``PaneCommands``
- ``SidebarView``
- ``TabMenu``
- ``WorkspaceIcons``

### Pane components

- ``PanesView``
- ``PaneSurfaceView``
- ``PaneContentView``
- ``PaneIconView``

### Registration macros

- ``Paneable()``
- ``Workspace(title:description:panes:)``

### Experimental renderers

- ``GridPanesView``
