import SwiftUI

struct ContentView: View {
    let compact = false
    @State private var pane = 0

    var body: some View {
        if compact {
            VStack(spacing: 18) {
                HStack(spacing: 20) {
                    Button("Field notes") { pane = 0 }
                    Button("Photos") { pane = 1 }
                    Button("Guide") { pane = 2 }
                }
                if pane == 0 {
                    FieldNotes()
                } else if pane == 1 {
                    ContactSheet()
                } else {
                    MissionGuide()
                }
                Spacer()
            }
            .padding(.top, 18)
        } else {
            HSplitView {
                FieldNotes()
                VSplitView {
                    ContactSheet()
                    MissionGuide()
                }
            }
        }
    }
}

struct FieldNotes: View {
    @State private var writing = false
    @State private var notes =
        "The first thing I notice is how little of the frame the Earth takes up. A blue crescent, barely wider than my thumb, hangs above a horizon the color of ash. The foreground is all texture. Each crater holds a pocket of shadow. Above it, the black sky gives the eye no sense of distance."
    @State private var scratch = "Compare the color plates."

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("LUNAR ATLAS    /    APOLLO 8")
                .font(.caption.bold()).foregroundStyle(.blue)
            Text("Earthrise").font(.largeTitle.bold())
            Text("Field notes  ·  24 December 1968").font(.headline)
            TextEditor(text: $notes).frame(height: 195)
            if writing {
                Text("Scratchpad").font(.headline)
                TextEditor(text: $scratch).frame(height: 108)
            } else {
                AsyncImage(url: URL(string: "https://emmanuel-defreitas.github.io/WorkspaceKit/atlas/Atlas/AS08-17-2670.jpg"))
                    .frame(width: 332, height: 120)
                Text("Lunar far side  /  NASA AS08-17-2670").font(.caption)
            }
            Button("Toggle scratchpad") { writing.toggle() }
            Spacer()
        }
        .padding(22)
    }
}

struct ContactSheet: View {
    @State private var photo = 0

    var body: some View {
        VStack(spacing: 10) {
            if photo == 0 {
                AsyncImage(url: URL(string: "https://emmanuel-defreitas.github.io/WorkspaceKit/atlas/Atlas/AS08-14-2383.jpg"))
                    .frame(width: 284, height: 190)
                Text("Earthrise").font(.headline)
            } else if photo == 1 {
                AsyncImage(url: URL(string: "https://emmanuel-defreitas.github.io/WorkspaceKit/atlas/Atlas/AS08-16-2593.jpg"))
                    .frame(width: 195, height: 190)
                Text("Earth from space").font(.headline)
            } else {
                AsyncImage(url: URL(string: "https://emmanuel-defreitas.github.io/WorkspaceKit/atlas/Atlas/AS08-17-2670.jpg"))
                    .frame(width: 310, height: 190)
                Text("Lunar far side").font(.headline)
            }
            HStack {
                Button("Previous") { photo = (photo + 2) % 3 }
                Spacer()
                Text("NASA  ·  \(photo + 1) / 3").font(.caption)
                Spacer()
                Button("Next") { photo = (photo + 1) % 3 }
            }
        }
        .padding(12)
    }
}

struct MissionGuide: View {
    @State private var topic = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("MISSION GUIDE").font(.caption.bold()).foregroundStyle(.blue)
            Text("Apollo 8").font(.title.bold())
            HStack {
                Button("Flight plan") { topic = 0 }
                Button("Crew") { topic = 1 }
                Button("Lunar orbit") { topic = 2 }
            }
            if topic == 0 {
                Text("Six days away from Earth").font(.headline)
                Text("On December 21, a Saturn V lifted off from Florida. The crew would orbit the Moon ten times before heading home.")
            } else if topic == 1 {
                Text("The crew").font(.headline)
                Text("Frank Borman commanded the mission. James Lovell navigated, and William Anders photographed the terrain.")
            } else {
                Text("On the far side").font(.headline)
                Text("The Moon blocked radio contact with Houston on each pass. On the fourth orbit the crew saw Earth rise above a gray horizon.")
            }
            Spacer()
        }
        .padding(22)
    }
}
