//
//  View+NSView.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/19/26.
//

import SwiftUI
import AppKit

    /// Strips the window down to its content while `isBare`: no background, no border, no
    /// shadow. The panes then fill the window edge to edge on their own. Demo only: the kit
    /// leaves the window to its host.
public struct WindowChrome: NSViewRepresentable {

    let view: NSView = .init()
    public func makeNSView(context: Context) -> NSView {
        return view
    }

    public func updateNSView(_ view: NSView, context: Context) {
        view.window?.backgroundColor = .clear
    }
}

private struct WindowChromeModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.background(WindowChrome())
    }
}

public struct TransparentWindowStyle: WindowStyle {
    public typealias _Body = AnyView

    public init () { }
}

extension WindowStyle where Self == TransparentWindowStyle {
    public static var transparent: TransparentWindowStyle { .init() }
}

extension View {
    public func presentedWindowStyle(_ style: TransparentWindowStyle) -> some View {
        modifier(WindowChromeModifier())
    }
}
