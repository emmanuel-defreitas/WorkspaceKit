import SwiftUI

// MiniSwift Studio · macOS project · Export > Web
// The browser host binds the named actions to accessible DOM controls.
struct ContentView: View {
    @State private var notes = "The first thing I notice is how little of the frame the Earth takes up. A blue crescent, barely wider than my thumb, hangs above a horizon the color of ash.\n\nThe foreground is all texture. Each crater holds a pocket of shadow. Above it, the black sky gives the eye no sense of distance.\n\nFor the print, keep the horizon low and leave the empty sky intact. Try the far side photograph on the facing page.\n\nIn the second frame, look for the curve of the Earth. The clouds reach almost to the edge of the disc.\n\nTry a tighter crop for the final plate. Leave enough room above the horizon to see where the shadows end."
    @State private var scratch = ""
    @State private var photo = 0
    @State private var selected = 0
    @State private var sidebar = true
    @State private var zoomed = false
    @State private var writing = false

    var body: some View {
        VStack {
            HStack {
                Button("Sidebar") { sidebar = !sidebar }
                Button("Field notes") { selected = 0 }
                Button("Contact sheet") { selected = 1 }
                Button("Mission guide") { selected = 2 }
                Button("Scratchpad") { selected = 3 }
                Button("Zoom") { zoomed = !zoomed }
                Button("Split") { writing = !writing }
            }
            HSplitView {
                VStack(alignment: .leading) {
                    Text("Earthrise").font(.largeTitle)
                    TextEditor(text: $notes)
                    if writing {
                        TextEditor(text: $scratch)
                    }
                }
                VSplitView {
                    VStack {
                        if photo == 0 {
                            Image("AS08-14-2383")
                            Text("Earthrise")
                        } else if photo == 1 {
                            Image("AS08-16-2593")
                            Text("Earth from space")
                        } else {
                            Image("AS08-17-2670")
                            Text("Lunar far side")
                        }
                        HStack {
                            Button("Previous photo") { photo = (photo + 2) % 3 }
                            Button("Next photo") { photo = (photo + 1) % 3 }
                        }
                    }
                    Text("Apollo 8")
                }
            }
        }
    }
}
