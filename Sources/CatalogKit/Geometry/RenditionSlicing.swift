import CoreGraphics
import Foundation

/// How a bitmap rendition is cut up so it can be drawn at a size other than its natural one:
/// its slice rects, and the mode its stretchable pieces fill their space by.
///
/// Unlike the annotation rects in ``RenditionMetrics``, these rects cut the artwork.
/// ``RenditionGeometry`` holds the two together.
public struct RenditionSlicing: Hashable, Sendable {

    /// The families whose rects are cap-inset geometry, and so can be edited as insets.
    ///
    /// One-part, many-part and filmstrip layouts are all absent: their rects mean something other than a resizable image's fixed margins.
    public enum Family: Hashable, Sendable {
        case threePartHorizontal
        case threePartVertical
        case ninePart
    }

    /// Which way a set of cuts runs, and so which way the guides that move them are drawn.
    public enum Axis: Hashable, Sendable, CaseIterable {
        /// Cuts across the width with vertical lines, separating columns.
        case columns

        /// Cuts down the height with horizontal lines, separating rows.
        case rows
    }

    /// The rects as an ordered grid of spans tiling the canvas.
    ///
    /// Every family is one of these, and so is a many-part strip: nine-part is three by three,
    /// three-part horizontal is three by one, a segmented control six by one.
    /// Spans rather than cut positions, because records do carry pieces of zero width.
    public struct Partition: Hashable, Sendable {
        /// The column widths, left to right.
        public var columns: [CGFloat]

        /// The row heights, top to bottom.
        public var rows: [CGFloat]

        public init(columns: [CGFloat], rows: [CGFloat]) {
            self.columns = columns
            self.rows = rows
        }
    }


    // MARK: -

    /// The slice rects as the record stores them: row-major, top-down, in a bottom-left origin.
    public var rects: [CGRect]

    /// How the bitmap is cut up and how its stretchable pieces fill their space, or nil for a rendition that isn't a sliced image.
    public var layout: SlicingMode?

    /// Whether there is neither a layout nor a rect.
    public var isEmpty: Bool { layout == nil && rects.isEmpty }

    /// How many pieces the bitmap is cut into, from the stored rects.
    public var sliceCount: Int {
        rects.isEmpty ? 1 : rects.count
    }

    /// Whether the rects are meaningful cap-inset geometry rather than the full image rect.
    public var isSliced: Bool { sliceCount > 1 }

    /// Which family the stored rects describe, or nil for geometry that isn't cap insets.
    ///
    /// Read from the rects rather than from ``layout``, which names only the resizing mode, not where the caps are.
    public var family: Family? {
        // A filmstrip's rects are animation frames that happen to look like a horizontal split
        guard layout != .animationFilmstrip else { return nil }

        switch rects.count {
            case 9:
                return .ninePart
            case 3 where rects[0].minX != rects[2].minX:
                return .threePartHorizontal
            case 3 where rects[0].minY != rects[2].minY:
                return .threePartVertical
            default:
                return nil
        }
    }

    /// The rects as the grid of spans they tile, or nil for a rect list that isn't one.
    ///
    /// What ``insets`` is for the cap families, generalized: it reaches the pieces of a many-part strip and the frames of a filmstrip,
    /// which have cuts to move and no margins to move them by.
    public var partition: Partition? { Partition(rects: rects) }

    /// How many frames a filmstrip holds, or nil for anything that isn't one.
    ///
    /// A filmstrip stores the width of one frame and the width of the rest, so the count is divided back out.
    public var frameCount: Int? {
        guard layout == .animationFilmstrip, let partition,
              partition.columns.count == 2, partition.columns[0] > 0
                else { return nil }

        return Int(partition.span(.columns) / partition.columns[0])
    }

    /// The frame counts this strip can be cut into evenly: the divisors of its width.
    ///
    /// Any other count leaves a partial frame and reads back as the next count down.
    /// Empty for anything that isn't a filmstrip.
    public var frameCounts: [Int] {
        guard frameCount != nil, let partition else { return [] }

        let span = Int(partition.span(.columns))
        guard span > 0 else { return [] }

        return (1 ... span).filter { span % $0 == 0 }
    }

    /// The canvas the rects tile, which is what an edit regenerates them against.
    public var bounds: CGRect {
        rects.dropFirst().reduce(rects.first ?? .zero) { $0.union($1) }
    }

    /// The fixed margins the rects describe.
    ///
    /// Zero on both axes a family doesn't split.
    public var insets: NSEdgeInsets {
        switch family {
            case .ninePart:
                return NSEdgeInsets(
                    top: rects[0].height,
                    left: rects[0].width,
                    bottom: rects[6].height,
                    right: rects[2].width
                )
            case .threePartHorizontal:
                return NSEdgeInsets(top: 0, left: rects[0].width, bottom: 0, right: rects[2].width)
            case .threePartVertical:
                return NSEdgeInsets(top: rects[0].height, left: 0, bottom: rects[2].height, right: 0)
            case nil:
                return NSEdgeInsets()
        }
    }


    // MARK: - Lifecycle

    public init(layout: SlicingMode? = nil, rects: [CGRect] = []) {
        self.layout = layout
        self.rects = rects
    }

}


// MARK: - Editing

extension RenditionSlicing {

    /// Rebuilds the rects around `insets`, keeping the canvas and the rect count as they are.
    ///
    /// - Returns: The receiver unchanged for a family with no inset geometry.
    public func applying(_ insets: NSEdgeInsets) -> RenditionSlicing {
        rebuilt(insets, on: bounds.size)
    }

    /// Moves the same margins onto a canvas of `size`, the stretchable middle taking the change.
    ///
    /// - Returns: The receiver unchanged for a many-part strip, whose cuts are pieces rather than margins, so no one piece can take the change.
    public func resized(to size: CGSize) -> RenditionSlicing {
        guard family == nil else { return rebuilt(insets, on: size) }
        guard rects.count == 1 else { return self }

        // Unsliced, but the one rect it carries is still what reports the canvas
        return RenditionSlicing(layout: layout, rects: [CGRect(origin: rects[0].origin, size: size)])
    }

    private func rebuilt(_ insets: NSEdgeInsets, on canvas: CGSize) -> RenditionSlicing {
        guard let family else { return self }

        let stored = self.insets
        let new = clamping(insets, to: canvas, family: family, stored: stored)

        // A three-part image is a grid with one span on its unsplit axis, so all three families share it
        let columns = [new.left, canvas.width - new.left - new.right, new.right]
        let rows = [new.top, canvas.height - new.top - new.bottom, new.bottom]

        let partition = Partition(
            columns: family == .threePartVertical ? [canvas.width] : columns,
            rows: family == .threePartHorizontal ? [canvas.height] : rows
        )

        return RenditionSlicing(layout: layout, rects: partition.rects)
    }

    /// Moves one internal cut, shoving the cuts it is dragged past along with it.
    ///
    /// Pieces may close completely, since a record can carry an empty piece.
    ///
    /// - Parameters:
    ///   - axis: Which way the cut runs.
    ///   - index: Which of that axis's ``Partition/dividers(_:)`` to move.
    ///   - position: Where the cut should land, measured from the left or the top.
    ///
    /// - Returns: The receiver unchanged for a rect list that isn't a grid, or an index that isn't one of its cuts.
    public func movingDivider(_ axis: Axis, _ index: Int, to position: CGFloat) -> RenditionSlicing {
        guard var partition else { return self }

        var cuts = partition.dividers(axis)
        guard cuts.indices.contains(index) else { return self }

        let span = partition.span(axis)
        cuts[index] = min(max(position.rounded(), 0), span)

        for other in cuts.indices where other != index {
            cuts[other] = other < index
                ? min(cuts[other], cuts[index])
                : max(cuts[other], cuts[index])
        }

        // Back to spans, which are the gaps between 0, every cut, and the far edge
        partition[axis] = zip([0] + cuts, cuts + [span]).map { $1 - $0 }

        return RenditionSlicing(layout: layout, rects: partition.rects)
    }

    /// Recuts a filmstrip into `count` frames of equal width.
    ///
    /// A count the width doesn't divide evenly leaves a partial frame. See ``frameCounts``.
    ///
    /// - Returns: The receiver unchanged for anything that isn't a filmstrip.
    public func settingFrameCount(_ count: Int) -> RenditionSlicing {
        guard frameCount != nil, let partition, count > 0 else { return self }

        return movingDivider(.columns, 0, to: partition.span(.columns) / CGFloat(count))
    }

    /// Rescales every rect for a new image size, preserving proportions.
    public func scaled(x: CGFloat, y: CGFloat) -> RenditionSlicing {
        RenditionSlicing(layout: layout, rects: rects.map {
            CGRect(
                x: $0.origin.x * x,
                y: $0.origin.y * y,
                width: $0.size.width * x,
                height: $0.size.height * y
            )
        })
    }

    private func clamping(
        _ insets: NSEdgeInsets,
        to size: CGSize,
        family: Family,
        stored: NSEdgeInsets
    ) -> NSEdgeInsets {
        // A sliced image keeps a pixel of stretchable middle, or there is nothing left to stretch
        let clamped = insets.clamped(to: size, allowEmpty: false, stored: stored)

        return NSEdgeInsets(
            top: family == .threePartHorizontal ? 0 : clamped.top,
            left: family == .threePartVertical ? 0 : clamped.left,
            bottom: family == .threePartHorizontal ? 0 : clamped.bottom,
            right: family == .threePartVertical ? 0 : clamped.right
        )
    }

}


// MARK: - Partition

extension RenditionSlicing.Partition {

    /// Reads a rect list as a grid, or fails where it isn't one.
    ///
    /// A list this can't reproduce exactly is refused rather than approximated,
    /// which is what makes ``RenditionSlicing/movingDivider(_:_:to:)`` safe to point at anything.
    public init?(rects: [CGRect]) {
        guard let first = rects.first else { return nil }

        let columns = rects.prefix { $0.minY == first.minY && $0.height == first.height }.count
        guard rects.count % columns == 0 else { return nil }

        self.init(
            columns: rects.prefix(columns).map(\.width),
            rows: stride(from: 0, to: rects.count, by: columns).map { rects[$0].height }
        )

        guard self.rects == rects else { return nil }
    }

    /// The rects this grid describes, row-major and top-down in the bottom-left origin the record stores them in.
    public var rects: [CGRect] {
        var built: [CGRect] = []
        var y = span(.rows)

        for row in rows {
            y -= row
            var x: CGFloat = 0

            for column in columns {
                built.append(CGRect(x: x, y: y, width: column, height: row))
                x += column
            }
        }

        return built
    }

    /// Accesses the spans along one axis: widths left to right, or heights top to bottom.
    public subscript(axis: RenditionSlicing.Axis) -> [CGFloat] {
        get {
            switch axis {
                case .columns: return columns
                case .rows: return rows
            }
        }
        set {
            switch axis {
                case .columns: columns = newValue
                case .rows: rows = newValue
            }
        }
    }

    /// Measures how far one axis runs, which is the canvas's width or its height.
    public func span(_ axis: RenditionSlicing.Axis) -> CGFloat {
        self[axis].reduce(0, +)
    }

    /// Finds where each internal cut sits, measured from the left or the top.
    ///
    /// - Returns: One fewer cut than the spans they separate, and none for an axis this grid doesn't cut.
    public func dividers(_ axis: RenditionSlicing.Axis) -> [CGFloat] {
        self[axis].dropLast().reduce(into: []) { cuts, span in
            cuts.append((cuts.last ?? 0) + span)
        }
    }

}
