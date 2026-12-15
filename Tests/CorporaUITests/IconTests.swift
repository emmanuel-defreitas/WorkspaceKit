//
//  IconTests.swift
//  CorporaUI
//
//  Created by Emmanuel De Freitas on 12/3/26.
//

import CorporaUI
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

    @Test func aJiggiconIsSavedAsItsID() throws {
        #expect(try saved(.jiggicon("tab-add")) == #"["tab-add"]"#)
    }

    @Test func aSymbolIsSavedWithItsPrefix() throws {
        #expect(try saved(.symbol(.plus)) == #"["sf:plus"]"#)
    }

    @Test func aBareIDReadsAsAJiggicon() throws {
        let icon = try read(#"["panel-left"]"#)
        #expect(icon.kind == .jiggicon)
        #expect(icon.name == "panel-left")
        #expect(icon.symbolName == nil)
    }

    @Test func aSymbolReadsBackAsItself() throws {
        let icon = try read(try saved(.symbol(.gearshape)))
        #expect(icon.kind == .symbol)
        #expect(icon.name == "gearshape")
        #expect(icon.symbolName == "gearshape")
    }

    @Test func aStandInSurvivesSaving() throws {
        let icon = try read(try saved(.jiggicon("tab-add", menu: .plusSquareOnSquare)))
        #expect(icon == .jiggicon("tab-add"))
        #expect(icon.symbolName == "plus.square.on.square")
    }

    @Test func theStandInDoesNotCountTowardsEquality() {
        let plain = Icon.jiggicon("tab-add")
        let withStandIn = Icon.jiggicon("tab-add", menu: .plusSquareOnSquare)
        #expect(plain == withStandIn)
        #expect(Set([plain, withStandIn]).count == 1)
    }

    @Test func aJiggiconAndASymbolOfTheSameNameDiffer() {
        #expect(Icon.jiggicon("folder") != Icon.symbol(.folder))
    }
}
