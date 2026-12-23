import AppKit
import CoreGraphics

/// What a renderer needs to draw either gradient kind.
///
/// Authoring details stay on the concrete type.
public protocol GradientRenderable: Sendable {

    /// Whether the ramp runs out from the center rather than along an axis.
    var isRadial: Bool { get }

    /// The direction a linear ramp runs, in degrees counterclockwise from left-to-right, as `NSGradient.draw(in:angle:)` takes it.
    var drawingAngle: Double { get }

    /// Whether the ramp sweeps around the center rather than out from it or along an axis.
    ///
    /// Always false for a named gradient.
    var isAngleSweep: Bool { get }

    /// Stops with a resolved color, in authored order.
    ///
    /// A stop whose color hasn't resolved is left out rather than drawn as a gap.
    var resolvedColorStops: [(color: CGColor, location: Double)] { get }

    /// Adjusts this gradient for drawing along a horizontal or vertical axis `length` points long.
    ///
    /// - Returns: The adjusted gradient, which differs from this one only for a PSD gradient with an edge pixel.
    func fitted(toAxisLength length: Double) -> Self

}


/// Rounds a gradient angle to a tenth of a degree in `0 ..< 360`, the form to show it in.
///
/// An angle worked out from a ramp's end points can be negative and carry rounding noise,
/// such as `-90.00000000000001` for a ramp running down, which this gives as `270`.
public func normalizedGradientAngle(_ angle: Double) -> Double {
    // In tenths, where the remainder is exact
    let grid = 0.1
    let tenths = (angle / grid).rounded().truncatingRemainder(dividingBy: 360 / grid)
    guard tenths != 0 else { return 0 }

    return (tenths < 0 ? tenths + 360 / grid : tenths) * grid
}


private let thumbnailSide: CGFloat = 64


extension GradientRenderable {

    public var isAngleSweep: Bool { false }

    public func fitted(toAxisLength length: Double) -> Self { self }

    /// This ramp as `NSGradient` draws it, with the midpoints and opacity ramp folded into its stops.
    public var nsGradient: NSGradient? {
        let resolved = resolvedColorStops.compactMap { stop -> (NSColor, CGFloat)? in
            guard let color = NSColor(cgColor: stop.color) else { return nil }
            return (color, CGFloat(stop.location))
        }
        guard !resolved.isEmpty else { return nil }

        return NSGradient(colors: resolved.map(\.0), atLocations: resolved.map(\.1), colorSpace: .sRGB)
    }

    /// Fills `rect` with this gradient, into whatever context is current.
    ///
    /// A gradient holding one color fills flat.
    public func draw(in rect: NSRect) {
        guard !isAngleSweep else { return drawAngleSweep(in: rect) }

        let resolved = resolvedColorStops
        guard resolved.count > 1 else {
            guard let sole = resolved.first.flatMap({ NSColor(cgColor: $0.color) }) else { return }

            sole.setFill()
            return rect.fill()
        }

        // CoreUI narrows an edge pixel only where the axis runs straight along x or y
        let isAxisAligned = !isRadial && drawingAngle.truncatingRemainder(dividingBy: 90) == 0
        let isHorizontal = drawingAngle.truncatingRemainder(dividingBy: 180) == 0
        let ramp = isAxisAligned ? fitted(toAxisLength: isHorizontal ? rect.width : rect.height) : self

        ramp.nsGradient?.drawRamp(in: rect, isRadial: isRadial, angle: drawingAngle)
    }

    private func drawAngleSweep(in rect: NSRect) {
        let stops = resolvedColorStops.reversed()
        guard !stops.isEmpty, let context = NSGraphicsContext.current?.cgContext else { return }

        let layer = CAGradientLayer()
        layer.type = .conic
        layer.frame = CGRect(origin: .zero, size: rect.size)
        layer.startPoint = CGPoint(x: 0.5, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 0.5)
        layer.colors = stops.map(\.color)
        layer.locations = stops.map { NSNumber(value: 1 - $0.location) }

        context.saveGState()
        context.translateBy(x: rect.minX, y: rect.minY)
        layer.render(in: context)
        context.restoreGState()
    }

    /// Rasterizes the ramp at exactly `pixelSize`.
    ///
    /// A gradient has no natural size, so there's no scale-factor form.
    ///
    /// - Returns: Nil when no stop's color resolved.
    public func cgImage(pixelSize size: CGSize) -> CGImage? {
        guard !resolvedColorStops.isEmpty, let ctx = CGContext.bitmap(size: size) else { return nil }

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        draw(in: CGRect(origin: .zero, size: size))
        NSGraphicsContext.restoreGraphicsState()

        return ctx.makeImage()
    }

    func previewImage(at size: PreviewContext.Size) -> CGImage? {
        switch size {
            case .natural(let scale):
                let side = thumbnailSide * scale
                return cgImage(pixelSize: CGSize(width: side, height: side))

            case .pixels(let pixelSize):
                return cgImage(pixelSize: pixelSize)

            case .points:
                return nil
        }
    }

}


extension NSGradient {

    /// Fills `rect` the way the gradient's own kind runs: along `angle`, or out from the center far enough to reach the corners.
    public func drawRamp(in rect: NSRect, isRadial: Bool, angle: Double = 0) {
        guard isRadial else { return draw(in: rect, angle: CGFloat(angle)) }

        let center = NSPoint(x: rect.midX, y: rect.midY)
        draw(
            fromCenter: center,
            radius: 0,
            toCenter: center,
            radius: hypot(rect.width, rect.height) / 2,
            options: [.drawsBeforeStartingLocation, .drawsAfterEndingLocation]
        )
    }

}


// MARK: - Content

extension RenditionContent {

    /// Reads the gradient this content carries, whichever of the two kinds it is.
    ///
    /// - Parameter color: The color a named gradient's stop resolves to, usually ``Catalog/color(named:appearance:)``.
    ///   A PSD gradient never asks.
    ///
    /// - Returns: Nil for content that isn't a gradient.
    public func gradient(color: (String) -> CGColor?) -> (any GradientRenderable)? {
        switch self {
            case .gradient(let gradient): return gradient
            case .namedColorGradient(let gradient): return gradient.resolved(color: color)
            default: return nil
        }
    }

}
