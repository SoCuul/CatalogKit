import CoreGraphics
import Foundation

/// A gradient whose stops reference catalog colors by name.
public struct RenditionNamedGradient: Hashable, Sendable, Codable {

    /// How the ramp is laid out, or nil only on a gradient built by hand.
    public var namedGradientType: NamedGradientType?

    /// Where the ramp starts, as fractions of the box.
    public var startPoint: CGPoint?

    /// Where the ramp ends, as fractions of the box.
    public var endPoint: CGPoint?

    /// The stops, in authored order.
    public var colorStops: [ColorStop]

    /// A single color stop: which catalog color it points at, and where.
    ///
    /// ``Catalog/color(named:appearance:)`` resolves the name to a color.
    public struct ColorStop: Hashable, Sendable, Codable {

        /// The name of the catalog color the stop points at.
        ///
        /// Nil only on a stop built by hand that hasn't been given one, which can't be written.
        public var name: String?

        /// Where the stop sits, 0 at the start of the ramp and 1 at the end.
        public var location: Double

        public init(name: String?, location: Double) {
            self.name = name
            self.location = location
        }
    }

    public init(namedGradientType: NamedGradientType?, startPoint: CGPoint?, endPoint: CGPoint?, colorStops: [ColorStop]) {
        self.namedGradientType = namedGradientType
        self.startPoint = startPoint
        self.endPoint = endPoint
        self.colorStops = colorStops
    }

    public var isRadial: Bool { namedGradientType == .radial }

    /// The direction the ramp runs in, derived from its start and end points since a named gradient stores no angle of its own.
    public var drawingAngle: Double {
        guard let startPoint, let endPoint else { return 0 }
        let dx = endPoint.x - startPoint.x
        // CoreUI points are screen coords (y down), NSGradient's are AppKit coords (y up)
        let dy = endPoint.y - startPoint.y
        return atan2(-dy, dx) * 180 / .pi
    }

}


// MARK: - Resolved

extension RenditionNamedGradient {

    /// A named gradient with a color for each of its stops, which is what it takes to draw one.
    public struct Resolved: GradientRenderable {

        public var isRadial: Bool
        public var drawingAngle: Double
        public var resolvedColorStops: [(color: CGColor, location: Double)]

    }

    /// Looks up each stop's color by name through `color`.
    ///
    /// - Returns: The resolved gradient, leaving out any stop with no color.
    public func resolved(color: (String) -> CGColor?) -> Resolved {
        var stops: [(color: CGColor, location: Double)] = []
        for stop in colorStops {
            guard let name = stop.name, let color = color(name) else { continue }

            stops.append((color, stop.location))
        }

        // An automatic gradient is its first color alone, and IconRendering designs the ramp
        if namedGradientType == .automatic, let base = stops.first?.color {
            let hasDirection = startPoint != nil && startPoint != endPoint

            return Resolved(
                isRadial: false,
                drawingAngle: hasDirection ? drawingAngle : -90,
                resolvedColorStops: AutomaticGradientRamp.generation27.stops(around: base)
            )
        }

        // A lone stop gets a transparent partner at the far end, so it draws as a ramp
        if stops.count == 1, let faded = stops[0].color.copy(alpha: 0) {
            let sole = stops[0]
            let partner = (color: faded, location: sole.location < 0.5 ? 1.0 : 0.0)
            stops = sole.location < 0.5 ? [sole, partner] : [partner, sole]
        }

        return Resolved(isRadial: isRadial, drawingAngle: drawingAngle, resolvedColorStops: stops)
    }

}


// MARK: - Named Gradient Type

extension RenditionNamedGradient {

    /// How a named gradient's ramp is laid out.
    public enum NamedGradientType: Int, Sendable, Codable, CaseIterable, CustomStringConvertible {
        case automatic = 0
        case linear = 1
        case radial = 2

        public var description: String {
            switch self {
                case .automatic: return "Automatic"
                case .linear: return "Linear"
                case .radial: return "Radial"
            }
        }

        public var toolTip: String {
            description + " Gradient"
        }
    }

}
