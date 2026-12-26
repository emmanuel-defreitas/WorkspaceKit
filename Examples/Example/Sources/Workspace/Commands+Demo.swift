//
//  Commands+Demo.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/25/26.
//

import SwiftUI
import WorkspaceCore

public struct DemoCommands: Commands {

    @Binding var workspace: WorkspaceController
    @Binding var samples: SampleLibrary

    public var body: some Commands {
        CommandMenu("Samples") {
            ForEach(Sample.allCases, id: \.self) { sample in
                Button("Open " + sample.rawValue) {
                    samples.open(sample, in: workspace)
                }
                .disabled(!workspace.canSplit(toward: .right))
            }
        }
    }
}
