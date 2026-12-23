import CoreGraphics
import Foundation

#if canImport(AppKit)
import AppKit
#endif

/// The annotation rects a rendition carries: up to five sets of margins that describe the artwork without cutting it.
///
/// Unlike the slice rects, they don't change how the image draws at another size.
/// Each entry's meaning comes from its position, which ``Role`` names.
public struct RenditionMetrics: Hashable, Sendable {

    /// What an entry means, given by its index in the record.
    ///
    /// The order matches what `assetutil` prints.
    /// All five are authored as Photoshop mask layers, reduced to their bounding boxes when the catalog is built.
    /// An imageset has no mask layers, so `actool` writes only the first.
    public enum Role: Int, CaseIterable, Hashable, Sendable, Describable {
        /// Padding baked into the artwork that layout must not count: a shadow, a glow, a focus ring.
        ///
        /// Xcode's `alignment-insets` and `assetutil`'s `AlignmentEdgeInsets`.
        /// CoreUI insets the drawn rect by these margins,
        /// so a `38` by `24` bezel with margins of `3, 2, 3, 2` lays out as the `32` by `20` control it looks like.
        case alignment = 0

        /// Where the control's own label goes, as `assetutil`'s `ContentInsets`.
        ///
        /// A measurement rather than something CoreUI draws with.
        case content = 1

        /// The text baseline, so a label sits on the control's baseline rather than its box.
        ///
        /// Only the entry's `top` carries meaning. See ``RenditionMetrics/baseline``.
        case baseline = 2

        /// Two further widget-specific rects with no fixed meaning, vended as measurements.
        ///
        /// The one control CoreUI draws with them is the slider.
        case auxiliary1 = 3
        case auxiliary2 = 4

        public var title: String {
            switch self {
                case .alignment:  return "Alignment"
                case .content:    return "Content"
                case .baseline:   return "Baseline"
                case .auxiliary1: return "Auxiliary 1"
                case .auxiliary2: return "Auxiliary 2"
            }
        }

        public var description: String {
            switch self {
                case .alignment:  return "Padding baked into the artwork that layout must not count.\nEg: a shadow, a glow, a focus ring."
                case .content:    return "Where the control's own text label goes."
                case .baseline:   return "The text baseline, to position a label on its control's baseline."
                case .auxiliary1: return "Primary widget-specific measurement which has no fixed meaning."
                case .auxiliary2: return "Secondary widget-specific measurement which has no fixed meaning."
            }
        }

        /// The color an editor draws this entry's rect in by default, chosen so five rects on one preview stay apart.
        public var overlayColor: CGColor {
            #if os(macOS)
            switch self {
                case .alignment:  return NSColor.systemRed.cgColor
                case .content:    return NSColor.systemOrange.cgColor
                case .baseline:   return NSColor.systemTeal.cgColor
                case .auxiliary1: return NSColor.systemIndigo.cgColor
                case .auxiliary2: return NSColor.systemPurple.cgColor
            }
            #else
            switch self {
                case .alignment:  return CGColor(red: 255 / 255, green: 56 / 255, blue: 60 / 255, alpha: 1)
                case .content:    return CGColor(red: 255 / 255, green: 141 / 255, blue: 40 / 255, alpha: 1)
                case .baseline:   return CGColor(red: 0, green: 195 / 255, blue: 208 / 255, alpha: 1)
                case .auxiliary1: return CGColor(red: 97 / 255, green: 85 / 255, blue: 245 / 255, alpha: 1)
                case .auxiliary2: return CGColor(red: 203 / 255, green: 48 / 255, blue: 224 / 255, alpha: 1)
            }
            #endif
        }
    }

    /// One entry: a set of edge margins, and the rect they leave inside the image.
    public struct Entry: Hashable, Sendable {

        /// The margins, in pixels of the image they were measured against.
        public var insets: NSEdgeInsets

        /// The size of the rect the margins leave, which is the image less the margins.
        public var innerSize: CGSize

        /// The image the margins are measured against, which the record only holds by implication.
        public var imageSize: CGSize {
            CGSize(
                width: innerSize.width + insets.left + insets.right,
                height: innerSize.height + insets.top + insets.bottom
            )
        }

        public init(insets: NSEdgeInsets, innerSize: CGSize) {
            self.insets = insets
            self.innerSize = innerSize
        }

        /// Moves the entry onto a canvas of `size`, keeping the margins and growing or shrinking the rect they leave.
        ///
        /// - Returns: The resized entry, or the receiver unchanged for a zeroed entry, which `actool` writes for a plain image.
        public func resized(to size: CGSize) -> Entry {
            guard imageSize.width > 0, imageSize.height > 0 else { return self }

            let new = insets.clamped(to: size, allowEmpty: true, stored: insets)

            return Entry(
                insets: new,
                innerSize: CGSize(
                    width: size.width - new.left - new.right,
                    height: size.height - new.top - new.bottom
                )
            )
        }

        /// Rescales the margins and the rect they leave by `x` and `y`.
        ///
        /// Keeps the entry proportional when a rendition's pixels are replaced at another resolution.
        public func scaled(x: CGFloat, y: CGFloat) -> Entry {
            Entry(
                insets: NSEdgeInsets(
                    top: insets.top * y,
                    left: insets.left * x,
                    bottom: insets.bottom * y,
                    right: insets.right * x
                ),
                innerSize: CGSize(width: innerSize.width * x, height: innerSize.height * y)
            )
        }

        public static func == (lhs: Entry, rhs: Entry) -> Bool {
            NSEdgeInsetsEqual(lhs.insets, rhs.insets) && lhs.innerSize == rhs.innerSize
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(insets.top)
            hasher.combine(insets.left)
            hasher.combine(insets.bottom)
            hasher.combine(insets.right)
            hasher.combine(innerSize.width)
            hasher.combine(innerSize.height)
        }
    }


    // MARK: -

    /// The entries in chunk order, so an entry's index is its role.
    ///
    /// A record stops short rather than padding: two and four are both common.
    public var entries: [Entry]

    /// Whether the record carries no entries.
    public var isEmpty: Bool { entries.isEmpty }

    /// The roles this rendition stores, in chunk order.
    public var storedRoles: [Role] {
        Role.allCases.filter { self[$0] != nil }
    }

    /// Whether any entry has a nonzero inset, in any role.
    ///
    /// `actool` writes an all-zero rect for every plain image, so a stored entry alone doesn't mean the image has geometry.
    public var hasGeometry: Bool {
        storedRoles.contains { role in
            let margins = insets(role)

            return margins.top != 0 || margins.left != 0
                || margins.bottom != 0 || margins.right != 0
        }
    }

    /// The alignment margins, or zero for a rendition that carries none.
    public var alignmentInsets: NSEdgeInsets { insets(.alignment) }

    /// The text baseline, as a distance up from the bottom of the image.
    ///
    /// Nil for a rendition carrying no ``Role/baseline`` entry.
    public var baseline: CGFloat? {
        guard let entry = self[.baseline], let image = self[.alignment]?.imageSize else { return nil }

        return image.height - entry.insets.top
    }

    /// Accesses one entry by role.
    ///
    /// - Returns: Nil when the record stops short of it.
    public subscript(role: Role) -> Entry? {
        entries.indices.contains(role.rawValue) ? entries[role.rawValue] : nil
    }


    // MARK: - Lifecycle

    public init(entries: [Entry] = []) {
        self.entries = entries
    }

    /// Reads the margins one role describes.
    ///
    /// Independent of ``RenditionSlicing/insets``: a rendition can have either, both or neither.
    ///
    /// - Returns: Zero for a rendition that doesn't carry the role.
    public func insets(_ role: Role) -> NSEdgeInsets {
        self[role]?.insets ?? NSEdgeInsets()
    }

}


// MARK: - Editing

extension RenditionMetrics {

    /// Rebuilds one entry around new margins, keeping the image they're measured against.
    ///
    /// Only the named role moves.
    ///
    /// - Returns: The receiver unchanged for a rendition that doesn't carry `role`.
    public func applying(_ insets: NSEdgeInsets, to role: Role) -> RenditionMetrics {
        guard let entry = self[role] else { return self }

        let image = entry.imageSize
        // An annotation rect may close all the way, with no middle here that has to survive
        let new = insets.clamped(to: image, allowEmpty: true, stored: entry.insets)
        let inner = CGSize(
            width: image.width - new.left - new.right,
            height: image.height - new.top - new.bottom
        )

        var moved = entries
        moved[role.rawValue] = Entry(insets: new, innerSize: inner)

        return RenditionMetrics(entries: moved)
    }

    /// Moves the baseline.
    ///
    /// - Returns: The receiver unchanged for a rendition carrying no baseline.
    public func applying(baseline: CGFloat) -> RenditionMetrics {
        guard let entry = self[.baseline], let image = self[.alignment]?.imageSize else { return self }

        let top = min(max((image.height - baseline).rounded(), 0), entry.imageSize.height)

        return applying(
            NSEdgeInsets(
                top: top,
                left: entry.insets.left,
                bottom: entry.insets.bottom,
                right: entry.insets.right
            ),
            to: .baseline
        )
    }

    /// Moves every entry onto a canvas of `size`. See ``Entry/resized(to:)``.
    public func resized(to size: CGSize) -> RenditionMetrics {
        RenditionMetrics(entries: entries.map { $0.resized(to: size) })
    }

    /// Rescales every entry for a new image size, preserving proportions.
    public func scaled(x: CGFloat, y: CGFloat) -> RenditionMetrics {
        RenditionMetrics(entries: entries.map { $0.scaled(x: x, y: y) })
    }

}
