/// Which variant of an asset a rendition is: its scale, appearance, idiom, state, and so on.
///
/// Each attribute holds the number the catalog stores, so an unrecognized value survives an edit.
/// The typed accessor beside it returns nil for such a value:
///
/// ```swift
/// rendition.key[.scale]      // 2
/// rendition.key.scale        // Optional(.two)
/// ```
///
/// An attribute left at zero is one the key doesn't set.
public struct RenditionKey: Hashable, Sendable {

    private var values: [UInt16]

    /// The attributes this key sets and their values, in the order CoreUI writes them.
    public var pairs: [(attribute: Attribute, value: UInt16)] {
        var pairs: [(attribute: Attribute, value: UInt16)] = []
        for attribute in Attribute.allCases where values[attribute.rawValue] != 0 {
            pairs.append((attribute, values[attribute.rawValue]))
        }

        return pairs
    }


    // MARK: - Lifecycle

    /// A key with every attribute at zero, which is what a record filed under no variant has.
    public init() {
        values = [UInt16](repeating: 0, count: Attribute.allCases.count)
    }

    /// A key setting `attributes` and leaving the rest at zero.
    public init(_ attributes: [Attribute: UInt16]) {
        self.init()

        for (attribute, value) in attributes {
            self[attribute] = value
        }
    }

    public subscript(attribute: Attribute) -> UInt16 {
        get { values[attribute.rawValue] }
        set { values[attribute.rawValue] = newValue }
    }

}


// MARK: - Codable

extension RenditionKey: Codable {

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let string = try container.decode(String.self)

        self.init()

        let malformed = DecodingError.dataCorruptedError(
            in: container,
            debugDescription: "\(string) isn't a list of attribute:value pairs"
        )

        var attribute: Attribute?
        var number: Int?
        for byte in string.utf8 {
            switch byte {
                case UInt8(ascii: "0") ... UInt8(ascii: "9"):
                    let next = (number ?? 0) * 10 + Int(byte - UInt8(ascii: "0"))
                    guard next <= UInt16.max else { throw malformed }

                    number = next

                case UInt8(ascii: ":"):
                    guard attribute == nil,
                          let raw = number,
                          let named = Attribute(rawValue: raw)
                        else { throw malformed }

                    attribute = named
                    number = nil

                case UInt8(ascii: ","):
                    guard let named = attribute, let value = number else { throw malformed }

                    self[named] = UInt16(value)
                    attribute = nil
                    number = nil

                default:
                    throw malformed
            }
        }

        if string.isEmpty {
            return
        }
        guard let last = attribute, let value = number else { throw malformed }

        self[last] = UInt16(value)
    }

    public func encode(to encoder: Encoder) throws {
        var string = ""
        for (attribute, value) in pairs {
            if !string.isEmpty {
                string += ","
            }
            string += "\(attribute.rawValue):\(value)"
        }

        var container = encoder.singleValueContainer()
        try container.encode(string)
    }

}


// MARK: - Variants

extension RenditionKey {

    struct VariantAddress: Hashable, Sendable {
        let identifier: UInt16
        let element: UInt16
        let part: UInt16
        let idiom: UInt16
        let appearance: UInt16
        let tint: UInt16
    }

    var variantAddress: VariantAddress {
        VariantAddress(
            identifier: self[.identifier],
            element: self[.element],
            part: self[.part],
            idiom: self[.idiom],
            appearance: self[.appearance],
            tint: self[.tint]
        )
    }

    /// Compares two keys by the attributes that pick an asset.
    ///
    /// - Returns: `true` when they differ at most in what a device picks between at draw time: scale, gamut, target, language.
    public func isVariant(of other: RenditionKey) -> Bool {
        variantAddress == other.variantAddress
    }

    func proximity(to other: RenditionKey) -> Int {
        var score = 0
        for attribute in [Attribute.appearance, .idiom, .displayGamut] {
            score = score << 1 | (self[attribute] == other[attribute] ? 1 : 0)
        }

        return score
    }

}


// MARK: - References

extension RenditionKey {

    /// Checks whether a lookup starting from `reference` can land on this key.
    ///
    /// A link or a layer names its target by the attributes that single it out and leaves the rest unset,
    /// so one reference answers to every scale and appearance of its target.
    ///
    /// - Returns: `true` when every attribute the reference sets is one this key holds the same value for.
    public func matches(reference: RenditionKey) -> Bool {
        for (attribute, value) in reference.pairs where self[attribute] != value {
            return false
        }

        return true
    }

}


// MARK: - Atlas Sheets

extension RenditionKey {

    /// The attributes that tell one atlas sheet apart from another sharing its name.
    ///
    /// Sortable, so that several sheets under one name can be numbered in a stable order.
    public struct AtlasSheetIdentity: Hashable, Comparable, Sendable {

        public let identifier: UInt16
        public let dimension1: UInt16
        public let dimension2: UInt16

        public static func < (lhs: Self, rhs: Self) -> Bool {
            (lhs.identifier, lhs.dimension1, lhs.dimension2)
                < (rhs.identifier, rhs.dimension1, rhs.dimension2)
        }
    }

    /// The three attributes that identify one atlas sheet among renditions sharing its name.
    public var atlasSheetIdentity: AtlasSheetIdentity {
        AtlasSheetIdentity(
            identifier: self[.identifier],
            dimension1: self[.dimension1],
            dimension2: self[.dimension2]
        )
    }

}


// MARK: - Typed Attributes

extension RenditionKey {

    /// The scale as a ``Scale``, or nil for a value it doesn't name.
    public var scale: Scale? { Scale(rawValue: self[.scale]) }

    /// The idiom and subtype as an ``Idiom``, or nil for a value it doesn't name.
    public var idiom: Idiom? { Idiom(rawIdiom: self[.idiom], rawSubtype: self[.subtype]) }

    /// The display gamut as a ``DisplayGamut``, or nil for a value it doesn't name.
    public var displayGamut: DisplayGamut? { DisplayGamut(rawValue: self[.displayGamut]) }

    /// The layer as a ``Layer``, or nil for a value it doesn't name.
    public var layer: Layer? { Layer(rawValue: self[.layer]) }

    /// The horizontal size class as a ``SizeClass``, or nil for a value it doesn't name.
    public var sizeClassHorizontal: SizeClass? { SizeClass(rawValue: self[.sizeClassHorizontal]) }

    /// The vertical size class as a ``SizeClass``, or nil for a value it doesn't name.
    public var sizeClassVertical: SizeClass? { SizeClass(rawValue: self[.sizeClassVertical]) }

    /// The control size as a ``Size``, or nil for a value it doesn't name.
    public var size: Size? { Size(rawValue: self[.size]) }

    /// The value as a ``Value``, or nil for a number it doesn't name.
    public var value: Value? { Value(rawValue: self[.value]) }

    /// The value the rendition animates away from, or nil for a number ``Value`` doesn't name.
    public var previousValue: Value? { Value(rawValue: self[.previousValue]) }

    /// The direction as a ``Direction``, or nil for a value it doesn't name.
    public var direction: Direction? { Direction(rawValue: self[.direction]) }

    /// The state as a ``State``, or nil for a value it doesn't name.
    public var state: State? { State(rawValue: self[.state]) }

    /// The state the rendition animates away from, or nil for a value ``State`` doesn't name.
    public var previousState: State? { State(rawValue: self[.previousState]) }

    /// The presentation state as a ``PresentationState``, or nil for a value it doesn't name.
    public var presentationState: PresentationState? { PresentationState(rawValue: self[.presentationState]) }

    /// The symbol weight as a ``GlyphWeight``, or nil for a value it doesn't name.
    public var glyphWeight: GlyphWeight? { GlyphWeight(rawValue: self[.glyphWeight]) }

    /// The symbol size as a ``GlyphSize``, or nil for a value it doesn't name.
    public var glyphSize: GlyphSize? { GlyphSize(rawValue: self[.glyphSize]) }

    /// The graphics class as a ``GraphicsClass``, or nil for a value it doesn't name.
    public var graphicsClass: GraphicsClass? { GraphicsClass(rawValue: self[.graphicsClass]) }

    /// The memory class as a ``MemoryClass``, or nil for a value it doesn't name.
    public var memoryClass: MemoryClass? { MemoryClass(rawValue: self[.memoryClass]) }

    /// The deployment target as a ``DeploymentTarget``, or nil for a value it doesn't name.
    public var deploymentTarget: DeploymentTarget? { DeploymentTarget(rawValue: self[.deploymentTarget]) }

    /// The element as an ``Element``, or nil for a value it doesn't name.
    ///
    /// Doesn't apply to ProKit catalogs, which number their own elements.
    public var element: Element? { Element(rawValue: self[.element]) }

    /// The part as a ``Part``, or nil for a value it doesn't name.
    ///
    /// Doesn't apply to ProKit catalogs, which number their own parts.
    public var part: Part? { Part(rawValue: self[.part]) }

}
