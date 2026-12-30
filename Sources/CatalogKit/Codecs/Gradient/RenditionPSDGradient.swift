import CoreGraphics

/// A Photoshop-style gradient whose stops hold their colors directly.
public struct RenditionPSDGradient: Sendable, Codable, GradientRenderable {

    /// Photoshop's gradient type as the record stores it. See ``style``.
    public var rawStyle: UInt32

    /// The direction a linear ramp runs, in degrees.
    public var drawingAngle: Double

    /// The compositing mode as stored. See ``blendMode``.
    public var rawBlendMode: Int

    /// A flat color mixed over the whole ramp at its own alpha.
    ///
    /// Nil where the gradient has none. See ``fillCoefficient``.
    @CodableCGColor public var fillColor: CGColor?

    /// Whether noise is mixed in to keep a smooth blend from banding.
    public var isDithered: Bool

    /// How far each blend curves instead of running straight between stops, Photoshop's smoothness.
    public var smoothingCoefficient: Double

    /// The authored color stops in order, each keeping its own alpha.
    ///
    /// ``resolvedColorStops`` folds the opacity ramp in.
    ///
    /// Two stops in a row at one location are a double stop: the ramp arrives at the first color and leaves from the second, a hard step.
    ///
    /// Empty for a gradient the catalog stores blank, which draws nothing and can't be written to another rendition.
    public var colorStops: [ColorStop]

    /// The opacity ramp, a second set of stops laid over the colors.
    ///
    /// Two in a row at one location are a double stop, as in ``colorStops``.
    public var opacityStops: [OpacityStop]

    /// Where the blend between consecutive stops reaches halfway: Photoshop's draggable diamond.
    ///
    /// One entry per gap between stops, a double stop's zero-width gap included.
    /// Empty when every midpoint sits halfway.
    public var colorMidpointLocations: [Double]

    /// Where the blend between consecutive opacity stops reaches halfway, one entry per gap.
    public var opacityMidpointLocations: [Double]

    /// How strongly the fill color mixes in, 0 to 1.
    ///
    /// This is the fill color's own alpha, so there is nothing to set without a ``fillColor``.
    public var fillCoefficient: Double {
        get { fillColor.map { Double($0.alpha) } ?? 0 }
        set { fillColor = fillColor?.copy(alpha: newValue) }
    }

    /// One authored color at a position along the ramp.
    public struct ColorStop: Sendable, Codable {

        /// The authored color.
        ///
        /// Nil only on a stop built by hand, since a decoded one always has one.
        @CodableCGColor public var color: CGColor?

        /// Where the stop sits, 0 at the start of the ramp and 1 at the end.
        public var location: Double

        public init(color: CGColor?, location: Double) {
            self.color = color
            self.location = location
        }
    }

    /// One opacity at a position along the ramp.
    public struct OpacityStop: Sendable, Codable {

        /// The opacity, 0 to 1.
        public var opacity: Double

        /// Where the stop sits, 0 at the start of the ramp and 1 at the end.
        public var location: Double

        public init(opacity: Double, location: Double) {
            self.opacity = opacity
            self.location = location
        }
    }

    public init(
        rawStyle: UInt32 = 0,
        drawingAngle: Double = 0,
        rawBlendMode: Int = 0,
        fillColor: CGColor? = nil,
        isDithered: Bool = false,
        smoothingCoefficient: Double = 0,
        colorStops: [ColorStop] = [],
        opacityStops: [OpacityStop] = [],
        colorMidpointLocations: [Double] = [],
        opacityMidpointLocations: [Double] = []
    ) {
        self.rawStyle = rawStyle
        self.drawingAngle = drawingAngle
        self.rawBlendMode = rawBlendMode
        self.fillColor = fillColor
        self.isDithered = isDithered
        self.smoothingCoefficient = smoothingCoefficient
        self.colorStops = colorStops
        self.opacityStops = opacityStops
        self.colorMidpointLocations = colorMidpointLocations
        self.opacityMidpointLocations = opacityMidpointLocations
    }

    /// How the ramp composites over what's beneath it, in CoreGraphics numbering.
    ///
    /// A value CoreGraphics doesn't name comes back as ``Rendition/Attributes/BlendMode/unknown(_:)``.
    public var blendMode: Rendition.Attributes.BlendMode {
        .init(rawValue: Int32(truncatingIfNeeded: rawBlendMode))
    }

    /// Photoshop's gradient type, as a FourCC.
    public struct Style: RawRepresentable, Hashable, Sendable, CustomStringConvertible {

        /// The OSType as the record stores it.
        public var rawValue: UInt32

        public init(rawValue: UInt32) { self.rawValue = rawValue }

        /// Photoshop's Linear: the ramp runs along the drawing angle.
        public static let linear = Style(rawValue: "Lnr ".fourCC)

        /// Photoshop's Radial: the ramp runs out from the center.
        public static let radial = Style(rawValue: "Rdl ".fourCC)

        /// Photoshop's Angle: the ramp sweeps around the center.
        public static let angle = Style(rawValue: "Angl".fourCC)

        /// Photoshop's Reflected: the ramp runs out from the center line both ways.
        public static let reflected = Style(rawValue: "Rflc".fourCC)

        /// Photoshop's Diamond: the ramp runs out from the center in a square.
        public static let diamond = Style(rawValue: "Dmnd".fourCC)

        public var description: String {
            switch self {
                case .linear: return "Linear"
                case .radial: return "Radial"
                case .angle: return "Angular (Sweep)"
                case .reflected: return "Reflected"
                case .diamond: return "Diamond"
                default: return rawValue.fourCC ?? "\(rawValue)"
            }
        }
    }

    /// Photoshop's gradient type, such as Linear or Radial.
    public var style: Style { Style(rawValue: rawStyle) }

    /// Whether the ramp runs out from a center rather than along an axis.
    ///
    /// True when ``rawStyle`` is ``Style/radial`` or 1, the two ways a record marks a radial ramp.
    public var isRadial: Bool {
        rawStyle == 1 || style == .radial
    }

    public var isAngleSweep: Bool { style == .angle }

    /// The ramp as stops a linear renderer can draw:
    /// the colors with the opacity ramp and the fill folded in, at every place either ramp changes course.
    ///
    /// A double stop comes out as two stops at one location, a hard step, and a smoothed ramp comes out sampled along its curve.
    public var resolvedColorStops: [(color: CGColor, location: Double)] {
        let fill = fillColor?.sRGBComponents.map { [Double($0.red), Double($0.green), Double($0.blue)] }
        let fillCoefficient = fillCoefficient

        // Neither smoothing nor a fill under a fading ramp runs straight between stops
        let showsFill = fill != nil && fillCoefficient > 0 && opacityStops.contains { $0.opacity < 1 }
        let isCurved = smoothingCoefficient > 0 || showsFill

        let colors = PSDRamp(
            stops: colorStops.compactMap { stop in
                stop.color?.sRGBComponents.map { (stop.location, [$0.red, $0.green, $0.blue, $0.alpha]) }
            },
            midpoints: colorMidpointLocations,
            smoothing: smoothingCoefficient,
            isCurved: isCurved
        )
        let opacities = PSDRamp(
            stops: opacityStops.map { ($0.location, [$0.opacity]) },
            midpoints: opacityMidpointLocations,
            smoothing: smoothingCoefficient,
            isCurved: isCurved
        )
        guard !colors.stops.isEmpty else { return [] }

        var result: [(color: CGColor, location: Double)] = []
        for location in Set(colors.breakpoints + opacities.breakpoints).sorted() {
            let sides = [PSDRamp.Side.arriving, .leaving].compactMap { side -> [Double]? in
                guard var color = colors.value(at: location, side) else { return nil }

                color[3] *= opacities.value(at: location, side)?.first ?? 1
                guard let fill, fillCoefficient > 0 else { return color }

                // The fill shows through wherever the ramp is translucent, and the result isn't premultiplied
                let under = fillCoefficient * (1 - color[3])
                let alpha = color[3] + under
                guard alpha > 0 else { return color }

                return (0 ..< 3).map { (color[$0] * color[3] + fill[$0] * under) / alpha } + [alpha]
            }

            for (index, components) in sides.enumerated() where index == 0 || components != sides[0] {
                guard let color = CGColor(colorSpace: .sRGBSpace, components: components.map { CGFloat($0) })
                else { continue }

                result.append((color, location))
            }
        }

        return result
    }

    /// Narrows each edge pixel to one point, the way the gradient draws along a horizontal or vertical axis `length` points long.
    ///
    /// An edge pixel is a double stop at an end of the ramp, or one less than 0.02 from it.
    /// The stop beside each such end moves to `min(1 / length, 0.15)` from that end, on the color and opacity ramps alike.
    ///
    /// - Returns: The fitted gradient, or this one unchanged for a ramp of fewer than four color stops.
    public func fitted(toAxisLength length: Double) -> RenditionPSDGradient {
        let colors = Self.joiningDoubles(Array(colorStops.indices), midpoints: []) { colorStops[$0].location }.stops
        let opacities = Self.joiningDoubles(Array(opacityStops.indices), midpoints: []) { opacityStops[$0].location }.stops
        guard length > 0, colors.count >= 4 else { return self }

        let width = min(1 / length, 0.15)
        let colorEdges = Self.edgePixelNeighbors(colors) { colorStops[$0].location }
        let opacityEdges = Self.edgePixelNeighbors(opacities) { opacityStops[$0].location }

        var fitted = self
        for index in colorEdges.leading { fitted.colorStops[index].location = width }
        for index in colorEdges.trailing { fitted.colorStops[index].location = 1 - width }
        for index in opacityEdges.leading { fitted.opacityStops[index].location = width }
        for index in opacityEdges.trailing { fitted.opacityStops[index].location = 1 - width }

        return fitted
    }

    private static func edgePixelNeighbors(
        _ stops: [(leadIn: Int, leadOut: Int?)],
        location: (Int) -> Double
    ) -> (leading: [Int], trailing: [Int]) {
        guard stops.count >= 2 else { return ([], []) }

        let first = stops[0]
        let second = stops[1]
        let beforeLast = stops[stops.count - 2]
        let last = stops[stops.count - 1]

        // A plain end only counts when a double stop sits right beside it, and only on a ramp of three or more
        let reach = stops.count >= 3 ? 0.02 : 0
        let leads = first.leadOut != nil
            || (second.leadOut != nil && location(second.leadIn) - location(first.leadIn) < reach)
        let trails = last.leadOut != nil
            || (beforeLast.leadOut != nil && location(last.leadIn) - location(beforeLast.leadIn) < reach)

        return (
            leads ? [second.leadIn, second.leadOut].compactMap { $0 } : [],
            trails ? [beforeLast.leadIn, beforeLast.leadOut].compactMap { $0 } : [],
        )
    }

}


private struct PSDRamp {

    enum Side {
        case arriving
        case leaving
    }


    // MARK: -

    // Enough straight pieces per half gap that a curved ramp lands within a 255th of the real one
    private static let samplesPerHalfGap = 8

    var stops: [(location: Double, value: [Double])]
    var midpoints: [Double]
    var smoothing: Double
    var isCurved: Bool

    var breakpoints: [Double] {
        stops.map(\.location) + stops.indices.dropLast().flatMap { gap -> [Double] in
            let start = stops[gap].location, width = stops[gap + 1].location - start
            let midpoint = midpoint(ofGap: gap)
            guard isCurved, width > 0 else { return midpoint == 0.5 ? [] : [start + width * midpoint] }

            return (1 ..< Self.samplesPerHalfGap * 2).map { sample in
                let step = Double(sample) / Double(Self.samplesPerHalfGap)
                let fraction = step <= 1 ? midpoint * step : midpoint + (1 - midpoint) * (step - 1)

                return start + width * fraction
            }
        }
    }

    func value(at location: Double, _ side: Side) -> [Double]? {
        guard let first = stops.first, let last = stops.last else { return nil }

        // A zero-width gap never matches, so a double stop is reached only from either side
        let gap = stops.indices.dropLast().first { index in
            let start = stops[index].location, end = stops[index + 1].location

            switch side {
                case .arriving: return start < location && location <= end
                case .leaving: return start <= location && location < end
            }
        }
        guard let gap else { return location <= first.location ? first.value : last.value }

        let start = stops[gap], end = stops[gap + 1]
        let fraction = (location - start.location) / (end.location - start.location)
        let midpoint = midpoint(ofGap: gap)
        let bend = fraction <= midpoint
            ? 0.5 * fraction / midpoint
            : 0.5 + 0.5 * (fraction - midpoint) / (1 - midpoint)

        // CoreUI's smoothing goes halfway to a smoothstep at most, and a coefficient past 1 adds nothing
        let smoothstep = bend * bend * (3 - 2 * bend)
        let blend = bend + min(max(smoothing, 0), 1) * (smoothstep - bend) / 2

        return zip(start.value, end.value).map { $0 + ($1 - $0) * blend }
    }

    // CoreUI swaps an out-of-range midpoint for the default
    private func midpoint(ofGap index: Int) -> Double {
        guard midpoints.indices.contains(index), midpoints[index] > 0, midpoints[index] < 1 else { return 0.5 }

        return midpoints[index]
    }

}
