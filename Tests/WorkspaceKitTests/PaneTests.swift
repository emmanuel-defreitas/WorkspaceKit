//
//  PaneTests.swift
//  Corpora
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import CorporaUI
import Foundation
import Testing
@testable import WorkspaceCore
@testable import WorkspaceKit

/// What a ``Pane`` shows for its icon, and how a saved one is read back.
@Suite struct PaneTests {

    @Test func aPaneWithoutAnIconShowsTheDefaultOne() {
        #expect(Pane(title: "Notes").displayIcon == Pane.defaultIcon)
        #expect(Pane(title: "Notes", icon: .docs).displayIcon == .docs)
    }

    @Test func aPaneKeepsItsIconWhenSaved() throws {
        let pane = Pane(title: "Notes", icon: .docs)
        let read = try JSONDecoder().decode(Pane.self, from: JSONEncoder().encode(pane))
        #expect(read == pane)
        #expect(read.icon?.symbol == Icon.docs.symbol)
    }

    /// Icons were once saved as a bare Jiggicons id.
    @Test func anIconSavedAsABareIDIsStillRead() throws {
        let json = #"{"id":"\#(UUID().uuidString)","title":"Notes","icon":"document-text"}"#
        let pane = try JSONDecoder().decode(Pane.self, from: Data(json.utf8))
        #expect(pane.icon == .docs)
    }
}

private extension Icon {
    static let docs = Icon.jiggicon("document-text", menu: .textDocument)
}
