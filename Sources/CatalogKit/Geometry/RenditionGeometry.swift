import CoreGraphics
import Foundation

/// A rendition's geometry: the rects that cut the artwork up, and the rects that only annotate it.
///
/// ``slicing`` changes how the image draws at another size.
/// ``metrics`` changes nothing about drawing and is read back as measurements.
public struct RenditionGeometry: Hashable, Sendable {

    /// The rects that cut the artwork, and the mode its stretchable pieces fill their space by.
    public var slicing: RenditionSlicing

    /// The annotation rects, which cut nothing.
    public var metrics: RenditionMetrics

    /// Whether neither half carries anything.
    public var isEmpty: Bool { slicing.isEmpty && metrics.isEmpty }

    /// Whether any of this describes a shape: cut-up artwork, or a rect that insets something.
    ///
    /// Not simply whether a metrics entry exists, since `actool` writes a zeroed one for every plain image.
    public var describesGeometry: Bool {
        slicing.isSliced || metrics.hasGeometry
    }


    // MARK: - Lifecycle

    public init(slicing: RenditionSlicing = .init(), metrics: RenditionMetrics = .init()) {
        self.slicing = slicing
        self.metrics = metrics
    }


    // MARK: - Editing

    /// Moves this geometry onto a canvas of `size`, keeping margins where they are rather than scaling them.
    ///
    /// What a packed member's crop needs: it's a window onto a sheet, so resizing shows more or fewer pixels instead of stretching.
    public func resized(to size: CGSize) -> RenditionGeometry {
        RenditionGeometry(slicing: slicing.resized(to: size), metrics: metrics.resized(to: size))
    }

    /// Rescales both halves from `oldSize` to `newSize`, keeping proportions.
    ///
    /// What replacement artwork of another size needs, so its insets stay the same fraction of the image.
    ///
    /// - Returns: The receiver unchanged when `oldSize` is empty or the two sizes agree.
    public func scaled(from oldSize: CGSize, to newSize: CGSize) -> RenditionGeometry {
        guard oldSize.width > 0, oldSize.height > 0, oldSize != newSize else { return self }

        let x = newSize.width / oldSize.width
        let y = newSize.height / oldSize.height

        return RenditionGeometry(
            slicing: slicing.scaled(x: x, y: y),
            metrics: metrics.scaled(x: x, y: y)
        )
    }

}


// MARK: - Clamping

extension NSEdgeInsets {

    func clamped(to size: CGSize, allowEmpty: Bool, stored: NSEdgeInsets) -> NSEdgeInsets {
        func pair(
            _ near: CGFloat, _ storedNear: CGFloat,
            _ far: CGFloat, _ storedFar: CGFloat,
            limit: CGFloat
        ) -> (CGFloat, CGFloat) {
            let ceiling = max(limit - (allowEmpty ? 0 : 1), 0)
            var near = min(max(near.rounded(), 0), ceiling)
            var far = min(max(far.rounded(), 0), ceiling)
            guard near + far > ceiling else { return (near, far) }

            if far == storedFar.rounded() { near = max(ceiling - far, 0) }
            else { far = max(ceiling - near, 0) }

            return (near, far)
        }

        let (left, right) = pair(left, stored.left, right, stored.right, limit: size.width)
        let (top, bottom) = pair(top, stored.top, bottom, stored.bottom, limit: size.height)

        return NSEdgeInsets(top: top, left: left, bottom: bottom, right: right)
    }

}
