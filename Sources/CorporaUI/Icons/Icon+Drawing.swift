//
//  Icon+Drawing.swift
//  CorporaUI
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import Foundation
import Jiggicons

/// The drawings behind a Jiggicons icon, by variant.
///
/// - Every variant but tonal comes from the icon's own Jiggicons data.
/// - Tonal is made here from the solid drawing, and kept once made.
/// - An SF Symbol has no drawing of its own: the system draws it.
extension Icon {

    /// The bundle that holds the drawings added with the Jiggicons CLI, one
    /// `<id>.jiggicon.json` each. The drawings of the paid icons belong to the app that
    /// bought them, so they are never part of this package.
    public static var drawings: Bundle = .main

    // MARK: - Tonal

    /// Tonal drawings already made, by icon id.
    private static var tonals: [String: JiggiconData] = [:]

    /// The icon's drawings for a variant. Every variant but tonal is in the icon's own data.
    func data(for variant: IconVariant) -> JiggiconData? {
        guard kind == .jiggicon else { return nil }
        return variant == .tonal ? tonalData : Jiggicons.icon(named: name)
    }

    /// The icon's data with its solid drawing made tonal: its first shape is dimmed to
    /// ``IconTheme/tonalOpacity``, and the rest stay solid.
    ///
    /// - That is Jiggicons' tonal for an icon made of two shapes, such as the two-pane
    ///   layouts. An icon whose tonal is drawn another way needs its own drawing.
    /// - It is made from the icon's file in ``drawings``. A free icon, which lives in the
    ///   Jiggicons package, is given back solid.
    private var tonalData: JiggiconData? {
        if let data = Self.tonals[name] { return data }

        let resource = "\(name).jiggicon"
        guard let url = Self.drawings.url(forResource: resource, withExtension: "json")
                ?? Self.drawings.url(forResource: resource, withExtension: "json", subdirectory: "Jiggicons"),
              var json = try? JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any],
              var variants = json["variants"] as? [String: Any],
              var solid = variants["solid"] as? [String: Any],
              let nodes = solid["nodes"] as? [Any]
        else { return Jiggicons.icon(named: name) }

        var isDimmed = false
        solid["nodes"] = Self.dimmingFirstPath(in: nodes, isDimmed: &isDimmed)
        variants["solid"] = solid
        json["variants"] = variants

        guard let encoded = try? JSONSerialization.data(withJSONObject: json),
              let data = try? JSONDecoder().decode(JiggiconData.self, from: encoded)
        else { return Jiggicons.icon(named: name) }

        Self.tonals[name] = data
        return data
    }

    /// A drawing's nodes with the first path found, however deep in its groups, dimmed.
    private static func dimmingFirstPath(in nodes: [Any], isDimmed: inout Bool) -> [Any] {
        nodes.map { node in
            guard !isDimmed, var node = node as? [String: Any] else { return node }
            if let children = node["g"] as? [Any] {
                node["g"] = dimmingFirstPath(in: children, isDimmed: &isDimmed)
            } else if node["d"] != nil {
                // `fo` is the path's fill opacity in the Jiggicons format.
                node["fo"] = IconTheme.tonalOpacity
                isDimmed = true
            }
            return node
        }
    }
}
