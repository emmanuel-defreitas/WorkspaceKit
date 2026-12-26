//
//  IconTests.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import WorkspaceUI
import Foundation
import SFSymbols
import Testing

/// What an ``Icon`` is equal to, and how it is saved and read back.
@Suite struct IconTests {

    /// An icon as it is saved inside a document.
    private func saved(_ icon: Icon) throws -> String {
        String(decoding: try JSONEncoder().encode([icon]), as: UTF8.self)
    }

    private func read(_ json: String) throws -> Icon {
        try #require(try JSONDecoder().decode([Icon].self, from: Data(json.utf8)).first)
    }

    @Test func aSymbolIsSavedAsItsName() throws {
        #expect(try saved(.symbol(.plus)) == #"["plus"]"#)
    }

    @Test func aSymbolReadsBackAsItself() throws {
        let icon = try read(try saved(.symbol(.gearshape)))
        #expect(icon == .symbol(.gearshape))
        #expect(icon.name == "gearshape")
    }

    @Test func aLegacyPrefixedSymbolIsStillRead() throws {
        #expect(try read(#"["sf:plus"]"#) == .symbol(.plus))
    }

    @Test func aLegacyDrawnIconReadsAsItsStandIn() throws {
        let icon = try read(#"[{"jiggicon":"tab-add","menu":"plus.square.on.square"}]"#)
        #expect(icon == .symbol(.plusSquareOnSquare))
    }
}
