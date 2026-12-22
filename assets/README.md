# WorkspaceKit media

The [Lunar Atlas example](../Examples/Example/README.md) provides the native window. The logo is the original package artwork.

| README media | DocC video | Interaction |
| --- | --- | --- |
| [Focus](panes.gif) | [MP4](../Sources/WorkspaceKit/WorkspaceKit.docc/assets/panes.mp4) | Page through the photos, zoom the contact sheet and restore the other panes |
| [Drag](drag.gif) | [MP4](../Sources/WorkspaceKit/WorkspaceKit.docc/assets/drag.mp4) | Resize a split and drag the guide below the document |
| [Split](split.gif) | [MP4](../Sources/WorkspaceKit/WorkspaceKit.docc/assets/split.mp4) | Split down and enter a comparison note |

To refresh the [screenshot](screenshot.png), launch the example in dark appearance and capture its 1200 × 760 point window without shadows. These clips use mouse and keyboard input in the running example. Advance the photo, zoom with ⇧⌘Return, advance again and restore. Resize the divider, drag Mission guide below Field notes, then focus the photo and press ⇧⌘D to write in the new pane.

Record the example window alone. Export silent H.264 with fast start, 1440 × 912 at 30 fps and yuv420p. The DocC catalog owns the videos so local builds work offline. Create the GIF from the matching video.

```sh
name=drag
ffmpeg -i "Sources/WorkspaceKit/WorkspaceKit.docc/assets/$name.mp4" \
  -filter_complex 'fps=14,scale=840:-2:flags=lanczos,split[x][y];[x]palettegen=max_colors=192[p];[y][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle' \
  -loop 0 "assets/$name.gif"
```

See the example README for NASA credits.
