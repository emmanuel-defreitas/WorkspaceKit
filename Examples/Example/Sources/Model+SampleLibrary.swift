import SwiftUI
import WorkspaceCore
import WorkspaceUI

enum Sample: String, CaseIterable {
    case document = "Field notes"
    case images = "Contact sheet"
    case web = "Mission guide"

    var icon: Icon {
        switch self {
        case .document: .symbol(.textDocument)
        case .images: .symbol(.photo)
        case .web: .symbol(.globe)
        }
    }
}

/// The same content can appear in a pane and its sidebar preview. Renaming a
/// pane or moving it between tabs leaves its document identity intact.
@Observable
final class SampleLibrary {
    var collection = WorkspaceCollection.starter()
    var notes: [Pane.ID: String] = [:]
    var selections: [Pane.ID: Int] = [:]
    private var samples: [Pane.ID: Sample] = [:]

    init() {
        guard let first = collection.selected.selectedTab?.focusedPaneID else { return }
        samples[first] = .document
        collection.updateSelected { workspace in
            workspace.name = "Lunar Atlas"
            workspace.updateSelectedTab { tab in
                tab.customTitle = "Apollo 8"
                tab.renamePane(first, to: Sample.document.rawValue)
                let sheet = makePane(.images)
                tab.split(first, toward: .right, adding: sheet, autobalance: true)
                tab.split(sheet.id, toward: .bottom, adding: makePane(.web), autobalance: true)
                tab.focus(first)
            }
        }
    }

    func sample(for pane: Pane) -> Sample? {
        samples[pane.id]
    }

    func open(_ sample: Sample, in controller: WorkspaceController) {
        guard let source = controller.selectedTab?.focusedPaneID,
              controller.canSplit(source, toward: .right) else { return }
        let pane = makePane(sample)
        controller.update { workspace in
            workspace.updateSelectedTab { tab in
                tab.split(source, toward: .right, adding: pane,
                          autobalance: controller.preferences.autobalancesSplits)
            }
        }
    }

    private func makePane(_ sample: Sample) -> Pane {
        let pane = Pane(title: sample.rawValue, icon: sample.icon)
        samples[pane.id] = sample
        return pane
    }
}
