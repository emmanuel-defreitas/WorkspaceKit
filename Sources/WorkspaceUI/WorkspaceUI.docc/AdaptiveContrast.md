# Adapt overlays to the content behind them

Sample what a view draws and pick a readable foreground over any image, page, or scroll position.

## Overview

Text floating over content has no fixed background: a photo can be night-black, a web page can scroll from a dark hero into a white article. The adaptive contrast components measure the average luminance of the pixels the content actually renders and classify the result as a `ColorScheme`: `.dark` means the content reads as dark, so overlays should use light foregrounds; `.light` means the opposite.

The sampled scheme travels three ways at once, so you can read it wherever the overlay lives:

| Channel | Use it when |
| --- | --- |
| The ``BackgroundSchemeReader`` content closure | The overlay is built in the same place as the content. |
| The `\.dynamicBackgroundScheme` environment value | The overlay sits anywhere inside the sampled container. |
| ``DynamicBackgroundSchemePreferenceKey`` | The adapting view is an ancestor, outside the container. |

Until a first sample succeeds, every channel hands back the system color scheme, so nothing flashes a guessed default.

## Read the scheme where you build the view

Wrap any content in a ``BackgroundSchemeReader``. The closure receives the current scheme and runs again whenever a new sample lands:

```swift
import SwiftUI
import WorkspaceUI

struct PosterView: View {
    var body: some View {
        BackgroundSchemeReader { scheme in
            Image("poster") // any image, dark or light, or any color
                .resizable()
                .scaledToFit()
                .overlay(alignment: .bottom) {
                    Text("Earthrise")
                        .font(.title.bold())
                        .foregroundStyle(scheme == .dark ? .white : .black)
                }
        }
    }
}
```

The reader finds its own sampling surface. Content backed by a scroll view or a web view is snapshotted through that surface, which clips to the viewport and never includes the floating overlays above it. Any other content falls back to the hosting view, clipped to the content's frame at sample time.

> Note: The hosting fallback snapshots everything drawn in the content's frame, overlays included. Keep overlays small relative to the content so they don't sway the average, or narrow the measurement with the reader's `detectionRect`.

## Sample a scroll view in place

When the content is already a `ScrollView`, a scrollable text view, or a `WKWebView`, apply `autoSampleBackgroundScheme(detectionRect:sampleInterval:threshold:)` instead of wrapping it. Views inside then read the result from the environment:

```swift
WebView(url: missionGuideURL)
    // Sample only the band a floating header covers.
    .autoSampleBackgroundScheme(detectionRect: CGRect(
        x: 0, y: 0, width: .greatestFiniteMagnitude, height: 60
    ))
    .overlay(alignment: .top) { FloatingHeader() }

struct FloatingHeader: View {
    @Environment(\.dynamicBackgroundScheme) private var scheme

    var body: some View {
        Text("Mission guide")
            .foregroundStyle(scheme == .dark ? .white : .black)
    }
}
```

Sampling runs after the first layout, again shortly after for content that renders asynchronously, and then throttled while the content scrolls or the window changes appearance.

## React from outside the sampled content

A view that owns the container — a pane wrapping its renderer's content, for example — cannot read the environment value injected inside it. Both the reader and the container bubble their result up through ``DynamicBackgroundSchemePreferenceKey``; observe it with `onScrollBackgroundSchemeChange(perform:)`:

```swift
struct PaneView: View {
    /// `nil` until a sampler below has reported; fall back to the system scheme.
    @State private var sampledScheme: ColorScheme?
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        PaneContent()
            .onScrollBackgroundSchemeChange { scheme in
                sampledScheme = scheme
            }
            .overlay(alignment: .top) {
                PaneHeader(scheme: sampledScheme ?? colorScheme)
            }
    }
}
```

## Tune the measurement

The reader and the scroll modifier share three parameters:

| Parameter | Default | Effect |
| --- | --- | --- |
| `detectionRect` | `nil` | The region to sample, in top-leading coordinates. `nil` samples the whole viewport, or the whole content for the reader's hosting fallback. Narrow it to the band an overlay actually covers. |
| `sampleInterval` | `0.12` | The minimum time in seconds between samples while scrolling or moving, so repeated triggers coalesce into one measurement. |
| `threshold` | `0.5` | The Rec. 709 relative luminance below which the background counts as dark. Raise it to switch to light foregrounds sooner; lower it to hold out for truly dark content. |

Scheme changes animate over a short ease, so a foreground that keys off the sampled value crossfades instead of snapping.
