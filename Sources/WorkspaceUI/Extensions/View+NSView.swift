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

/// A style token used by the presented-window modifier to request a clear background.
public struct TransparentWindowStyle: WindowStyle {
    public typealias _Body = AnyView

    /// Creates a transparent presentation style.
    public init () { }
}

extension WindowStyle where Self == TransparentWindowStyle {
    /// The clear-background presentation style.
    public static var transparent: TransparentWindowStyle { .init() }
}

extension View {
    /// Clears the hosting window’s background by attaching an AppKit view.
    public func presentedWindowStyle(_ style: TransparentWindowStyle) -> some View {
        modifier(WindowChromeModifier())
    }
}

#if os(macOS)
import AppKit

public struct PlatformBackdropBlur: NSViewRepresentable {
    public var material: NSVisualEffectView.Material = .contentBackground

    public init() { }

    public func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.autoresizingMask = [.width, .height]
        view.material = material
        view.blendingMode = .withinWindow
        view.state = .active
        return view
    }

    public func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
    }
}

#elseif os(iOS)
import UIKit

public struct PlatformBackdropBlur: UIViewRepresentable {
    var style: UIBlurEffect.Style = .systemUltraThinMaterial

   public func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }

   public func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: style)
    }
}
#endif
