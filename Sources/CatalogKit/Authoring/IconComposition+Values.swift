import Foundation

extension IconComposition {

    public enum BlendMode: String, Codable, Hashable, Sendable, CaseIterable {
        case normal
        case multiply
        case screen
        case overlay
        case darken
        case lighten
        case softLight = "soft-light"
        case hardLight = "hard-light"
        case plusDarker = "plus-darker"
        case plusLighter = "plus-lighter"
    }

    /// Whether a group's layers catch the light one by one or as a whole.
    public enum Lighting: String, Codable, Hashable, Sendable {
        case individual
        case combined
    }

    /// Where a group's specular highlight sits.
    ///
    /// Written as a Bool for ``off`` and ``automatic``.
    public enum Specular: Hashable, Sendable {
        case off
        case automatic
        case inside
        case outside
    }

    /// A group's background blur, written as `null` for ``none``.
    public enum BlurMaterial: Hashable, Sendable {
        case none
        case strength(Double)
    }

    public struct Position: Hashable, Sendable {
        /// The scale, relative to the artwork's own size.
        public var scale: Double
        /// The offset from the canvas center, y down.
        public var translation: Point

        public init(scale: Double = 1, translation: Point = Point(x: 0, y: 0)) {
            self.scale = scale
            self.translation = translation
        }
    }

    public struct Shadow: Codable, Hashable, Sendable {
        public enum Kind: String, Codable, Hashable, Sendable {
            case automatic
            case none
            case neutral
            /// Takes its color from the layers, where ``neutral`` stays gray.
            case layerColor = "layer-color"
        }

        public var kind: Kind
        public var opacity: Double

        public init(kind: Kind, opacity: Double) {
            self.kind = kind
            self.opacity = opacity
        }
    }

    public struct Translucency: Codable, Hashable, Sendable {
        public var enabled: Bool
        public var value: Double

        public init(enabled: Bool, value: Double) {
            self.enabled = enabled
            self.value = value
        }
    }

    public struct Refractivity: Codable, Hashable, Sendable {
        public var enabled: Bool
        public var strength: Double
        public var depth: Double

        public init(enabled: Bool, strength: Double, depth: Double) {
            self.enabled = enabled
            self.strength = strength
            self.depth = depth
        }
    }

    /// Whether a group's or layer's art flips for right-to-left languages.
    public struct AssetMirroring: Codable, Hashable, Sendable {
        /// Whether the art flips, or nil to take the parent's setting, up to the whole icon's.
        public var mirrorable: Bool?

        public init(mirrorable: Bool?) {
            self.mirrorable = mirrorable
        }
    }

    /// Which platforms draw the icon in a circle and which in a rounded square.
    public struct SupportedPlatforms: Codable, Hashable, Sendable {
        /// The platforms that draw the icon in a rounded square.
        public enum Squares: Hashable, Sendable {
            /// All platforms not listed under circles.
            case shared
            case platforms([String])
        }

        public var circles: [String]?
        public var squares: Squares?

        public init(circles: [String]? = nil, squares: Squares? = nil) {
            self.circles = circles
            self.squares = squares
        }
    }

    /// A point, written as `{"x": …, "y": …}` in an orientation and as a pair in a translation.
    public struct Point: Hashable, Sendable {
        public var x: Double
        public var y: Double

        public init(x: Double, y: Double) {
            self.x = x
            self.y = y
        }
    }

}


// MARK: - Fill

extension IconComposition {

    public enum Fill: Hashable, Sendable {
        /// Derived from the background.
        case automatic
        case none
        case systemLight
        case systemDark
        case solid(Color)
        /// One color, which Icon Composer spreads into a gradient of its own.
        case automaticGradient(Color, orientation: Orientation?)
        case linearGradient([Color], orientation: Orientation?)
    }

    /// Where a gradient runs, in unit coordinates of what it fills, y down.
    public struct Orientation: Codable, Hashable, Sendable {
        public var start: Point
        public var stop: Point

        public init(start: Point, stop: Point) {
            self.start = start
            self.stop = stop
        }
    }

    /// A color written as `<space>:<components>`, as in `display-p3:0.37255,0.80784,0.96863,1.00000`.
    public struct Color: Hashable, Sendable {
        public enum Space: String, Hashable, Sendable {
            case sRGB = "srgb"
            case extendedSRGB = "extended-srgb"
            case displayP3 = "display-p3"
            case gray
            case extendedGray = "extended-gray"
        }

        public var space: Space
        /// Red, green, blue and alpha, or white and alpha for the gray spaces.
        public var components: [Double]

        public init(space: Space, components: [Double]) {
            self.space = space
            self.components = components
        }
    }

}


// MARK: - Codable

extension IconComposition.Specular: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()

        if let enabled = try? container.decode(Bool.self) {
            self = enabled ? .automatic : .off
            return
        }
        switch try container.decode(String.self) {
            case "inside": self = .inside
            case "outside": self = .outside
            case let other:
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unknown specular \(other)")
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
            case .off: try container.encode(false)
            case .automatic: try container.encode(true)
            case .inside: try container.encode("inside")
            case .outside: try container.encode("outside")
        }
    }

}


extension IconComposition.BlurMaterial: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()

        self = container.decodeNil() ? .none : .strength(try container.decode(Double.self))
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
            case .none: try container.encodeNil()
            case .strength(let strength): try container.encode(strength)
        }
    }

}


extension IconComposition.SupportedPlatforms.Squares: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()

        if let platforms = try? container.decode([String].self) {
            self = .platforms(platforms)
        }
        else if try container.decode(String.self) == "shared" {
            self = .shared
        }
        else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unknown squares value")
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
            case .shared: try container.encode("shared")
            case .platforms(let platforms): try container.encode(platforms)
        }
    }

}


extension IconComposition.Point: Codable {

    private enum CodingKeys: String, CodingKey {
        case x
        case y
    }

    public init(from decoder: any Decoder) throws {
        if var pair = try? decoder.unkeyedContainer() {
            x = try pair.decode(Double.self)
            y = try pair.decode(Double.self)
        }
        else {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            x = try container.decode(Double.self, forKey: .x)
            y = try container.decode(Double.self, forKey: .y)
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(x, forKey: .x)
        try container.encode(y, forKey: .y)
    }

}


extension IconComposition.Position: Codable {

    private enum CodingKeys: String, CodingKey {
        case scale
        case translation = "translation-in-points"
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        scale = try container.decode(Double.self, forKey: .scale)
        translation = try container.decode(IconComposition.Point.self, forKey: .translation)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(scale, forKey: .scale)
        // `icon.json` stores a translation as an `[x, y]` array, not the keyed object a Point encodes as
        try container.encode([translation.x, translation.y], forKey: .translation)
    }

}


extension IconComposition.Fill: Codable {

    private enum CodingKeys: String, CodingKey {
        case solid
        case automaticGradient = "automatic-gradient"
        case linearGradient = "linear-gradient"
        case orientation
    }

    private static let named: [String: Self] = [
        "automatic": .automatic,
        "none": .none,
        "system-light": .systemLight,
        "system-dark": .systemDark,
    ]

    public init(from decoder: any Decoder) throws {
        if let name = try? decoder.singleValueContainer().decode(String.self) {
            guard let fill = Self.named[name] else {
                throw DecodingError.dataCorrupted(
                    DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Unknown fill \(name)")
                )
            }
            self = fill
            return
        }

        let container = try decoder.container(keyedBy: CodingKeys.self)
        let orientation = try container.decodeIfPresent(IconComposition.Orientation.self, forKey: .orientation)

        if let color = try container.decodeIfPresent(IconComposition.Color.self, forKey: .solid) {
            self = .solid(color)
        }
        else if let color = try container.decodeIfPresent(IconComposition.Color.self, forKey: .automaticGradient) {
            self = .automaticGradient(color, orientation: orientation)
        }
        else {
            let colors = try container.decode([IconComposition.Color].self, forKey: .linearGradient)
            self = .linearGradient(colors, orientation: orientation)
        }
    }

    public func encode(to encoder: any Encoder) throws {
        if let name = Self.named.first(where: { $0.value == self })?.key {
            var container = encoder.singleValueContainer()
            try container.encode(name)
            return
        }

        var container = encoder.container(keyedBy: CodingKeys.self)

        switch self {
            case .solid(let color):
                try container.encode(color, forKey: .solid)
            case .automaticGradient(let color, let orientation):
                try container.encode(color, forKey: .automaticGradient)
                try container.encodeIfPresent(orientation, forKey: .orientation)
            case .linearGradient(let colors, let orientation):
                try container.encode(colors, forKey: .linearGradient)
                try container.encodeIfPresent(orientation, forKey: .orientation)
            case .automatic, .none, .systemLight, .systemDark:
                break
        }
    }

}


extension IconComposition.Color: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let string = try container.decode(String.self)
        let parts = string.split(separator: ":", maxSplits: 1)

        guard parts.count == 2,
              let space = Space(rawValue: String(parts[0]))
                else { throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unknown color \(string)") }

        let components = parts[1].split(separator: ",").compactMap { Double($0) }
        self.init(space: space, components: components)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        let components = components.map { String(format: "%.5f", $0) }.joined(separator: ",")

        try container.encode("\(space.rawValue):\(components)")
    }

}
