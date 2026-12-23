import CoreGraphics
import Foundation

/// One layer of a symbol in one rendering mode: the artwork it covers and the annotations its style rule carries.
public struct SymbolLayer {

    /// A rendering mode a symbol can draw in, each with its own set of layers.
    public enum Mode: String, CaseIterable, Hashable, Sendable {
        case monochrome
        case multicolor
        case hierarchical
    }

    /// One piece of artwork a layer covers.
    public struct Shape {

        /// One step in composing a shape that is built up rather than outlined.
        public struct Piece {
            /// The piece's outline, in the document's canvas with y pointing down.
            public var path: CGPath

            /// Whether the piece is cut out of the pieces before it rather than added to them.
            public var erases: Bool
        }

        /// The shape's outline, in the document's canvas with y pointing down.
        ///
        /// Empty for a shape built from ``pieces``.
        public var path: CGPath

        /// The steps the shape is composed from, in order, when it isn't a plain outline.
        public var pieces: [Piece]
    }


    // MARK: -

    /// The style rule the layer is annotated by, such as `multicolor-1:systemRedColor`.
    public var name: String

    /// The layer's place in its mode, counting from the back.
    public var index: Int

    /// What follows the colon in the name: a color name in multicolor, a level in hierarchical.
    public var suffix: String?

    /// Every declaration of the layer's style rule, by property, including any that have no accessor here.
    public var properties: [String: String]

    /// The artwork the layer covers, back to front.
    public var shapes: [Shape]

    /// How opaque the layer is drawn.
    ///
    /// An eraser is commonly 0: it only cuts.
    public var opacity: Double { number("opacity") ?? 1 }

    /// Whether the layer cuts its artwork out of the layers behind it before it is drawn.
    public var clearsBehind: Bool { flag("-sfsymbols-clear-behind") }

    /// The layer's own color, which a multicolor layer named `custom` carries.
    public var fillColor: CGColor? { properties["fill"].flatMap(CGColor.fromHex(_:)) }

    /// The group of layers this one animates with in a symbol effect, or nil when it isn't grouped.
    public var motionGroup: Int? { number("-sfsymbols-motion-group").map { Int($0) } }

    /// Whether the layer is marked to pulse whenever the symbol's Pulse effect plays.
    public var alwaysPulses: Bool { flag("-sfsymbols-always-pulses") }

    /// Whether the layer is marked to rotate whenever the symbol's Rotate effect plays.
    public var alwaysRotates: Bool { flag("-sfsymbols-always-rotates") }

    /// Whether the layer is marked to breathe whenever the symbol's Breathe effect plays.
    public var alwaysBreathes: Bool { flag("-sfsymbols-always-breathes") }

    /// The layer's tags, which an effect uses to pick out a badge or a slash.
    public var tags: [String] { list("-sfsymbols-layer-tags") }

    /// The variable value from which the layer is lit, or nil when it always is.
    public var variableThreshold: Double? { number("-sfsymbols-variable-threshold") }

    /// Where the layer's stroke starts and how far it runs when the variable value draws it.
    public var variableDraw: (offset: Double, length: Double)? {
        let values = list("-sfsymbols-variable-draw").compactMap(Double.init)
        return values.count == 2 ? (values[0], values[1]) : nil
    }


    // MARK: - Lifecycle

    init(name: String, index: Int, suffix: String?, properties: [String: String], shapes: [Shape]) {
        self.name = name
        self.index = index
        self.suffix = suffix
        self.properties = properties
        self.shapes = shapes
    }

    // Nil for a class that doesn't number a layer, as in `monochrome-0` and `multicolor-1:white`
    init?(name: String, style: [String: String], shape: Shape) {
        let parts = name.split(separator: ":", maxSplits: 1)
        guard let index = parts.first?.split(separator: "-").last.flatMap({ Int($0) }) else { return nil }

        self.init(name: name, index: index, suffix: parts.dropFirst().first.map(String.init), properties: style, shapes: [shape])
    }

    private func number(_ property: String) -> Double? {
        properties[property].flatMap(Double.init)
    }

    private func flag(_ property: String) -> Bool {
        properties[property] == "true"
    }

    private func list(_ property: String) -> [String] {
        properties[property]?.split(separator: " ").map(String.init) ?? []
    }

}


// MARK: - Reading

extension SymbolLayer.Mode {
    // The mode a class such as `hierarchical-2:primary` annotates a layer for
    init?(className: String) {
        guard let mode = Self.allCases.first(where: { className.hasPrefix($0.rawValue + "-") }) else { return nil }
        self = mode
    }
}


extension SymbolLayer.Shape {
    init(_ shape: SVGDocument.Shape) {
        var toCanvas = shape.transform
        path = shape.outline.copy(using: &toCanvas) ?? shape.outline
        pieces = shape.pieces.map { Piece(path: $0.outline.copy(using: &toCanvas) ?? $0.outline, erases: $0.erases) }
    }
}
