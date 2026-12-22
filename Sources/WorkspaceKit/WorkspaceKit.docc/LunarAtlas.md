# Tour the Lunar Atlas example

Explore three kinds of sample content without a network connection or a user document.

## Launch the example

Download the [example source](https://github.com/emmanuel-defreitas/WorkspaceKit/tree/feat/pane-drag-poc/Examples/Example). From the repository root, generate the local Swift package consumer with Tuist. In Xcode select the Example scheme and run it on My Mac.

```sh
cd Examples/Example
tuist generate
```

The window starts on the Apollo 8 tab. The left pane contains an editable field journal and a photograph. Use the arrows in **Contact sheet** to browse three NASA images. **Mission guide** renders bundled HTML in WebKit. Choose Crew or Lunar orbit to jump to a section.

## Rearrange the reference material

Drag the horizontal divider down to enlarge the photograph. Move **Mission guide** by its title to the lower edge of **Field notes**. Watch the other panes resize before release. The blue space is the proposed destination.

@Video(source: "drag.mp4", alt: "The photo grows as the divider moves down. The guide lifts, previews several destinations and lands below the notes.")

## Write a comparison

Click the photo, press Shift-Command-D and type a reminder in the new scratchpad. Choose **Samples** to open another prefilled document, photo viewer or web page beside the focused pane. If right splits are disabled, widen the window or close a pane.

@Video(source: "split.mp4", alt: "The focused photo splits downward into a photo and an editable scratchpad. The user types Compare the color plates.")

## Follow the implementation

- `WorkspaceExample.swift` wires the scene, menu and preference environment.
- `Model+SampleLibrary.swift` seeds a layout and keeps notes and image indices under stable pane IDs.
- `View+SamplePane.swift` renders the four content choices. The web view loads its local file only during creation, preserving its anchor through resize.
- `Atlas` holds the HTML and photographs. See the [NASA mission overview](https://www.nasa.gov/mission/apollo-8/) for background.

The journal is fictional. The app resets its isolated sample state on launch. Copy its rendering pattern into your app and add durable document storage before editing real data.
