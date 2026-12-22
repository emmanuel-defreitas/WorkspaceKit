# Lunar Atlas

A standalone SwiftUI demo of the local WorkspaceKit package. The journal is fictional. The page and photos are bundled, so the app runs offline after dependency resolution.

![The journal beside a photo viewer and a WebKit mission guide](../../assets/screenshot.png)

## Run

Use Xcode with a SwiftSyntax 604-compatible toolchain and [Tuist](https://tuist.dev). Generate the project, then select the **Example** scheme on **My Mac**.

```sh
cd Examples/Example
tuist generate
```

To build from the command line after generation, run these commands from the repository root.

```sh
xcodebuild -workspace Examples/Example/Example.xcworkspace -scheme Example \
  -destination 'platform=macOS' -derivedDataPath ExampleDerivedData build
open ExampleDerivedData/Build/Products/Debug/Example.app
```

## Try it

1. Edit **Field notes** and browse the photos by swiping or clicking the arrows in **Contact sheet**.
2. Click **Crew** in the local **Mission guide**. Drag its header to the bottom of the notes.
3. Focus a photograph and press **⇧⌘Return** twice to zoom and restore it.
4. Press **⇧⌘D** to open a scratchpad below it. Drag the divider to resize and double-click to balance.
5. Choose **Samples** to open another document, contact sheet or web page. The Panes menu controls headers, animation and focus behavior.

The example starts fresh on launch. Preferences use the isolated `co.exegia.WorkspaceKit.Example.state` suite. [SampleLibrary](Sources/Model+SampleLibrary.swift) holds layout, text and photo selections in memory. [SamplePane](Sources/View+SamplePane.swift) renders that state and creates a WebKit view for the local page. The [scene](Sources/WorkspaceExample.swift) supplies the controller, toolbar and menus.

## Photo credits

The [Apollo 8 mission overview](https://www.nasa.gov/mission/apollo-8/) provides historical context. Photographs courtesy of NASA, with no affiliation or endorsement implied.

- [Earthrise, AS08-14-2383](https://images-assets.nasa.gov/image/as08-14-2383/as08-14-2383~large.jpg)
- [Earth from space, AS08-16-2593](https://images-assets.nasa.gov/image/AS08-16-2593/AS08-16-2593~large.jpg)
- [Lunar far side, AS08-17-2670](https://science.nasa.gov/3d-resources/moon-lunar-far-side/)

See [NASA’s media usage guidelines](https://www.nasa.gov/nasa-brand-center/images-and-media/) before reusing the photographs.
