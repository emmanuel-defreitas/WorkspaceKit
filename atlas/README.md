# Lunar Atlas for the web

[Open the demo](https://emmanuel-defreitas.github.io/WorkspaceKit/atlas/) · [Native example](https://github.com/emmanuel-defreitas/WorkspaceKit/tree/dev/Examples/Example)

This browser adaptation uses MiniSwift’s WebAssembly export for selection, zoom, sidebar, scratchpad visibility and the carousel. The browser renders the panes, manages their positions and keeps editable text in memory. Reloading resets the demo. Narrow windows show one pane at a time.

## Rebuild the Swift portion

1. Create a macOS project in [MiniSwift Studio](https://www.miniswift.run/studio/). Replace the default `ContentView.swift` with the one in this directory.
2. Choose **Export → Web**. Unzip the download and copy `app.wasm`, `stdlib.wasm`, `engine.min.js` and `ui.json` together. Keep this directory’s custom `index.html`.
3. Run `python3 -m http.server 8080 --bind 127.0.0.1` at the root of the `gh-pages` checkout. Open [the local demo](http://127.0.0.1:8080/atlas/).
4. Cycle all three photos, edit a note, drag the mission guide under the journal, resize a pane and open a scratchpad. Check the same content with a narrow viewport.

The host binds buttons by their Swift titles and reads image names and captions from the generated view tree. Recheck these bindings after updating MiniSwift. Keep `atlas/` when replacing the DocC site on this branch.

The photos and mission text come from [the native Atlas resources](https://github.com/emmanuel-defreitas/WorkspaceKit/tree/0.2.0/Examples/Example/Sources/Atlas). The guide uses a dark background to match the web workspace. Photography courtesy of NASA.
