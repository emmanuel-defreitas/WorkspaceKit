//
//  SegmentedPicker+View.swift
//  WorkspaceUI
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import SFSymbols
import SwiftUI

/// A segmented control that fills the width it is given: a capsule track whose segments
/// share it equally, and a pill of glass that glides to the one that's picked.
///
/// - Each segment leads with its icon, drawn solid while it is picked, then its title.
/// - A segment can end with a count in a small capsule, such as how many tabs there are.
/// - A title that doesn't fit is cut short; the icon and the count always show.
/// - Under Reduce Motion the pill moves at once.
/// - To play a sound as the choice changes, hand in a binding that does
///   (`binding.playing(.select)`).
///
/// ```swift
/// SegmentedPickerView("Section", selection: $section, segments: [
///     .init(.general, title: "General", icon: .symbol(.listBulletRectangle)),
///     .init(.tabs, title: "Tabs", icon: .symbol(.squareOnSquare), count: 3),
/// ])
/// ```
public struct SegmentedPickerView<Value: Hashable>: View {

    /// One choice of the control.
    public struct Segment: Identifiable {
        /// The value written to the selection when this segment is chosen.
        public let value: Value
        /// The label identifying this choice.
        public let title: String
        /// The symbol drawn alongside the segment title.
        public let icon: Icon
        /// The number in the segment's capsule. `nil` draws none.
        public var count: Int?

        public var id: Value { value }

        /// Associates a selectable value with its title, symbol and optional count.
        public init(_ value: Value, title: String, icon: Icon, count: Int? = nil) {
            self.value = value
            self.title = title
            self.icon = icon
            self.count = count
        }
    }

    /// What the control picks, for VoiceOver.
    private let title: String
    @Binding private var selection: Value
    private let segments: [Segment]

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.appearsActive) private var appearsActive
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var pill
    @State private var hovered: Value?

    /// Builds a picker whose selected segment follows the supplied binding.
    public init(_ title: String, selection: Binding<Value>, segments: [Segment]) {
        self.title = title
        self._selection = selection
        self.segments = segments
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(segments) { segment in
                button(for: segment)
            }
        }
        .padding(SegmentedPickerTheme.trackInset)
        .frame(maxWidth: .infinity)
        .frame(height: SegmentedPickerTheme.trackHeight)
        .background {
            Capsule()
                .fill(SegmentedPickerTheme.trackFill(colorScheme, windowIsActive: appearsActive))
                .blendMode(SegmentedPickerTheme.fillBlendMode(colorScheme))
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }

    private func button(for segment: Segment) -> some View {
        let isSelected = segment.value == selection
        let isHovered = hovered == segment.value

        return Button {
            withAnimation(reduceMotion ? nil : SegmentedPickerTheme.animation) { selection = segment.value }
        } label: {
            HStack(spacing: SegmentedPickerTheme.spacing) {
                IconView(icon: segment.icon, variant: isSelected ? .solid : .duotone, side: SegmentedPickerTheme.iconSide)
                Text(segment.title)
                    .lineLimit(1)
                if let count = segment.count {
                    countBadge(count, isSelected: isSelected)
                }
            }
            .font(.callout)
            .fontWeight(.medium)
            .foregroundStyle(isSelected || isHovered ? .primary : .secondary)
            .padding(.horizontal, SegmentedPickerTheme.segmentInset)
            .frame(maxWidth: .infinity)
            .frame(height: SegmentedPickerTheme.segmentHeight)
            .background {
                if isSelected {
                    Color.clear
                        .glassEffect(SegmentedPickerTheme.selectionGlass(colorScheme), in: .capsule)
                        .matchedGeometryEffect(id: "pill", in: pill)
                }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .linkPointer()
        .onHover { hovered = $0 ? segment.value : hovered == segment.value ? nil : hovered }
        .animation(SegmentedPickerTheme.hoverAnimation, value: isHovered)
        .accessibilityLabel(segment.title)
        .accessibilityValue(segment.count.map { "\($0)" } ?? "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func countBadge(_ count: Int, isSelected: Bool) -> some View {
        Text(count, format: .number)
            .font(.caption2)
            .fontWeight(.semibold)
            .monospacedDigit()
            .contentTransition(.numericText(value: Double(count)))
            .foregroundStyle(SegmentedPickerTheme.countText(isSelected: isSelected, scheme: colorScheme))
            .padding(.horizontal, SegmentedPickerTheme.countInset)
            .frame(minWidth: SegmentedPickerTheme.countSide)
            .frame(height: SegmentedPickerTheme.countSide)
            .background(SegmentedPickerTheme.countFill(isSelected: isSelected, scheme: colorScheme), in: .capsule)
            .overlay {
                if colorScheme == .light {
                    Capsule().strokeBorder(
                        SegmentedPickerTheme.countOutline,
                        lineWidth: SegmentedPickerTheme.countOutlineWidth
                    )
                }
            }
            .animation(reduceMotion ? nil : SegmentedPickerTheme.animation, value: count)
            // Never squeezed out by a long title.
            .fixedSize()
    }
}

#Preview {
    @Previewable @State var selection = "tabs"

    SegmentedPickerView("Section", selection: $selection, segments: [
        .init("general", title: "General", icon: .symbol(.listBulletRectangle)),
        .init("tabs", title: "Tabs", icon: .symbol(.squareOnSquare), count: 3),
    ])
    .padding(24)
    .frame(width: 260)
}
