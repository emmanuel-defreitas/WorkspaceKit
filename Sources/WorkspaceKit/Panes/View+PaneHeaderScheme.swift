//
//  View+PaneHeaderScheme.swift
//  WorkspaceKit
//

import AppKit
import SwiftUI
import WebKit
import WorkspaceUI

/// Reads how light or dark a pane's content is right behind its header.
///
/// Placed behind the content, it photographs the band the header floats over and reports the
/// scheme whose text reads best there. The header itself is never in the picture, so its own
/// colors can't feed back into the reading. The content needs no code of its own: scroll
/// views, text editors, web views and plain SwiftUI drawing are all read the same way.
struct PaneHeaderSchemeReader: NSViewRepresentable {
    /// Height of the band along the top of the pane that the header covers.
    let bandHeight: CGFloat
    /// Whether the header is up. Nothing is read without one.
    var isHeaderShown = true
    let onChange: (ColorScheme) -> Void

    func makeNSView(context: Context) -> PaneHeaderSchemeView { PaneHeaderSchemeView() }

    func updateNSView(_ view: PaneHeaderSchemeView, context: Context) {
        view.onChange = onChange
        view.bandHeight = bandHeight
        view.isHeaderShown = isHeaderShown
    }
}

/// The view behind ``PaneHeaderSchemeReader``, which decides when to look and at what.
final class PaneHeaderSchemeView: NSView {
    var onChange: ((ColorScheme) -> Void)?
    var bandHeight: CGFloat = 0
    var isHeaderShown = false {
        didSet { if isHeaderShown, !oldValue { settle() } }
    }

    /// The least time between two readings while the content scrolls.
    private static let interval: Duration = .milliseconds(100)
    /// When to look again after something that may still be drawing or animating.
    private static let settleDelays: [Duration] = [.zero, .milliseconds(200), .milliseconds(400), .milliseconds(900)]
    /// How often to look at content that changes by itself, such as a page that has loaded.
    private static let idleInterval: Duration = .seconds(1)

    private let sampler = RegionLuminanceSampler()
    private var scheme: ColorScheme?
    private var reading: Task<Void, Never>?
    private var needsReading = false
    private var settling: Task<Void, Never>?
    private var idling: Task<Void, Never>?
    private var eventMonitor: Any?

    override var isFlipped: Bool { true }
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        window == nil ? stop() : start()
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        read()
    }

    /// The content takes a moment to redraw for a new appearance.
    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        if window != nil { settle() }
    }

    private func start() {
        guard eventMonitor == nil else { return }
        // Every way AppKit scrolls: the wheel, the keyboard, a scroller, or code.
        NotificationCenter.default.addObserver(
            self, selector: #selector(contentDidScroll), name: NSView.boundsDidChangeNotification, object: nil)
        // Web pages scroll out of process, so their scrolling only shows in the events.
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.scrollWheel, .leftMouseUp, .keyDown]) { [weak self] event in
            MainActor.assumeIsolated {
                if event.window === self?.window { self?.settle() }
            }
            return event
        }
        idling = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: Self.idleInterval)
                guard let self else { return }
                if window?.occlusionState.contains(.visible) == true { read() }
            }
        }
        settle()
    }

    private func stop() {
        NotificationCenter.default.removeObserver(self)
        if let eventMonitor { NSEvent.removeMonitor(eventMonitor) }
        eventMonitor = nil
        [reading, settling, idling].forEach { $0?.cancel() }
        reading = nil
    }

    @objc private func contentDidScroll(_ notification: Notification) {
        guard let clip = notification.object as? NSView, clip.window === window,
              convert(bounds, to: nil).intersects(clip.convert(clip.bounds, to: nil)) else { return }
        read()
    }

    /// Reads now, and again as the content finishes scrolling, loading or redrawing.
    private func settle() {
        settling?.cancel()
        settling = Task { [weak self] in
            for delay in Self.settleDelays {
                try? await Task.sleep(for: delay)
                guard !Task.isCancelled else { return }
                self?.read()
            }
        }
    }

    /// Takes one reading, then another if more was asked for in the meantime.
    private func read() {
        needsReading = true
        guard reading == nil, window != nil else { return }
        reading = Task { [weak self] in
            while let self, needsReading, !Task.isCancelled {
                needsReading = false
                if let luminance = await measure(), !Task.isCancelled { report(luminance) }
                try? await Task.sleep(for: Self.interval)
            }
            if !Task.isCancelled { self?.reading = nil }
        }
    }

    private func report(_ luminance: Double) {
        let latest = BackgroundContrast.scheme(over: luminance, keeping: scheme)
        guard latest != scheme else { return }
        scheme = latest
        onChange?(latest)
    }

    /// The luminance behind the header, or `nil` while there is nothing to read.
    private func measure() async -> Double? {
        let band = CGRect(x: 0, y: 0, width: bounds.width, height: min(bandHeight, bounds.height))
        guard isHeaderShown, !band.isEmpty, !isHiddenOrHasHiddenAncestor, let content = contentView else { return nil }
        // Web pages draw out of process and come out blank with the rest of the content.
        for page in content.descendants(of: WKWebView.self) {
            let region = page.convert(band, from: self).intersection(page.bounds)
            guard region.height > band.height / 2, region.width > band.width / 2 else { continue }
            return await sampler.relativeLuminance(of: page.topLeading(region), in: page)
        }
        let region = content.convert(band, from: self).intersection(content.bounds)
        guard !region.isEmpty else { return nil }
        return await sampler.relativeLuminance(of: content.topLeading(region), in: content)
    }

    /// The largest view around this one that holds the pane's content but not its header.
    /// `nil` while the pane shows no header, when nobody needs the reading.
    private var contentView: NSView? {
        var content: NSView?
        var ancestor = superview
        while let view = ancestor {
            if !view.descendants(of: PaneHeaderMarkerView.self).isEmpty { return content }
            content = view
            ancestor = view.superview
        }
        return nil
    }
}

private extension NSView {
    func descendants<Kind: NSView>(of kind: Kind.Type) -> [Kind] {
        subviews.flatMap { view in
            (view as? Kind).map { [$0] } ?? view.descendants(of: kind)
        }
    }

    /// A rect in this view's own coordinates, measured from its top-leading corner instead.
    func topLeading(_ rect: CGRect) -> CGRect {
        CGRect(
            x: rect.minX - bounds.minX,
            y: isFlipped ? rect.minY - bounds.minY : bounds.maxY - rect.maxY,
            width: rect.width, height: rect.height)
    }
}

// MARK: - Backdrop

/// The blur under a pane's header, in the light or dark look its content calls for.
///
/// A wash of the same scheme lies over the blur, so the title keeps its contrast where a
/// photo is bright in one corner and dark in the other. Both fade out below the title.
struct PaneHeaderBackdrop: View {
    let scheme: ColorScheme

    /// How strongly the wash evens out what's behind the title.
    private static let wash = 0.3

    var body: some View {
        Rectangle()
            .fill(.thinMaterial)
            .overlay((scheme == .dark ? Color.black : .white).opacity(Self.wash))
            .environment(\.colorScheme, scheme)
            .mask {
                LinearGradient(
                    stops: [
                        .init(color: .black, location: 0),
                        .init(color: .black, location: 0.55),
                        .init(color: .clear, location: 1),
                    ],
                    startPoint: .top, endPoint: .bottom)
            }
            .background(PaneHeaderMarker())
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Marks the header in the view tree, where ``PaneHeaderSchemeView`` tells it from content.
private struct PaneHeaderMarker: NSViewRepresentable {
    func makeNSView(context: Context) -> PaneHeaderMarkerView { PaneHeaderMarkerView() }
    func updateNSView(_ view: PaneHeaderMarkerView, context: Context) {}
}

final class PaneHeaderMarkerView: NSView {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}
