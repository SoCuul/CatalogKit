import CoreGraphics

/// One Photoshop-style layer effect, as a value.
///
/// Parameters keep the units and ranges the preset stores them in:
/// sizes and distances in pixels at the authored scale, angles in degrees, opacities 0 to 1.
///
/// A nil color is one the effect doesn't carry, which draws as black.
public enum RenditionEffect: Sendable, Equatable, Codable {

    /// A bevel or emboss shading the shape's edge, its highlight and shadow halves colored separately.
    case bevelEmboss(BevelEmboss)

    /// A flat color composited over the shape.
    case colorOverlay(ColorOverlay)

    /// A shadow cast behind the shape, `distance` away along `angle`.
    case dropShadow(DropShadow)

    /// A shadow cast inside the shape's edge.
    case innerShadow(InnerShadow)

    /// A glow spreading outward from the shape's edge.
    case outerGlow(OuterGlow)

    /// A glow spreading inward from the shape's edge.
    case innerGlow(InnerGlow)

    /// A two-color gradient composited over the shape, top to bottom.
    case gradientOverlay(GradientOverlay)

    /// A second drop shadow composited alongside the first.
    ///
    /// Unlike ``dropShadow(_:)``, it has no blend mode, since the preset doesn't store one for it.
    case extraShadow(ExtraShadow)

    /// Opacity applied to the shape mask *before* the effects composite over it.
    case shapeOpacity(Double)

    /// Opacity applied to the composited result.
    case outputOpacity(Double)

    /// A hue/saturation shift, optionally tinting toward a color.
    case hueSaturation(HueSaturation)

    /// An unmodeled effect type, carried by its type code so the rest of the preset still reads.
    ///
    /// A preset holding one can't be rebuilt.
    case unsupported(type: String)

    /// Which effect this is, or nil for an unsupported one.
    public var kind: Kind? {
        switch self {
            case .bevelEmboss: return .bevelEmboss
            case .colorOverlay: return .colorOverlay
            case .dropShadow: return .dropShadow
            case .innerShadow: return .innerShadow
            case .outerGlow: return .outerGlow
            case .innerGlow: return .innerGlow
            case .gradientOverlay: return .gradientOverlay
            case .extraShadow: return .extraShadow
            case .shapeOpacity: return .shapeOpacity
            case .outputOpacity: return .outputOpacity
            case .hueSaturation: return .hueSaturation
            case .unsupported: return nil
        }
    }

    /// Whether CoreUI keeps this effect's geometry at its authored pixel size when compositing at another scale.
    ///
    /// A preview holding one composites at its authored size and scales up, losing sharpness.
    /// An ``unsupported(type:)`` effect counts too, since its geometry is unknown and a soft preview beats a wrong one.
    public var resistsRescaling: Bool {
        switch self {
            case .extraShadow:
                return true
            case .dropShadow, .innerShadow, .outerGlow, .innerGlow, .bevelEmboss,
                 .colorOverlay, .gradientOverlay, .shapeOpacity, .outputOpacity, .hueSaturation:
                return false
            case .unsupported:
                return true
        }
    }

}


// MARK: - Settings

extension RenditionEffect {

    /// A bevel's style, sizes, and highlight and shadow colors.
    ///
    /// No angle, altitude or blend modes: a preset doesn't store them, so every bevel is lit and blended the same way.
    public struct BevelEmboss: Sendable, Equatable, Codable {

        /// Where the bevel sits against the shape's edge, the way Photoshop names its bevel styles.
        ///
        /// Only ``outer`` grows past the shape.
        /// CoreUI draws ``emboss``, ``pillowEmboss`` and ``strokeEmboss`` the same.
        public enum Style: UInt32, CaseIterable, Sendable, Codable, CustomStringConvertible {
            case outer = 0
            case inner = 1
            case emboss = 2
            case pillowEmboss = 3
            case strokeEmboss = 4

            public var description: String {
                switch self {
                    case .outer: return "Outer Bevel"
                    case .inner: return "Inner Bevel"
                    case .emboss: return "Emboss"
                    case .pillowEmboss: return "Pillow Emboss"
                    case .strokeEmboss: return "Stroke Emboss"
                }
            }
        }


        // MARK: -

        public var style: Style
        public var blurSize: UInt64
        public var softenSize: UInt64
        @CodableCGColor public var highlightColor: CGColor?
        public var highlightOpacity: Double
        @CodableCGColor public var shadowColor: CGColor?
        public var shadowOpacity: Double
    }

    /// A color overlay's color, opacity and blend mode.
    public struct ColorOverlay: Sendable, Equatable, Codable {
        @CodableCGColor public var color: CGColor?
        public var opacity: Double
        public var blendMode: BlendMode

        /// Whether the system swaps ``color`` for the accent color when it draws the effect.
        public var isTintable: Bool
    }

    /// A drop shadow's color, blur, spread, distance and angle.
    public struct DropShadow: Sendable, Equatable, Codable {
        @CodableCGColor public var color: CGColor?
        public var opacity: Double
        public var blendMode: BlendMode
        public var blurSize: UInt64
        public var spread: UInt64
        public var distance: UInt64
        public var angle: Int16
    }

    /// An inner shadow's color, blur, distance and angle.
    public struct InnerShadow: Sendable, Equatable, Codable {
        @CodableCGColor public var color: CGColor?
        public var opacity: Double
        public var blendMode: BlendMode
        public var blurSize: UInt64
        public var distance: UInt64
        public var angle: Int16
    }

    /// An outer glow's color, blur and spread.
    public struct OuterGlow: Sendable, Equatable, Codable {
        @CodableCGColor public var color: CGColor?
        public var opacity: Double
        public var blendMode: BlendMode
        public var blurSize: UInt64
        public var spread: UInt64
    }

    /// An inner glow's color and blur.
    public struct InnerGlow: Sendable, Equatable, Codable {
        @CodableCGColor public var color: CGColor?
        public var opacity: Double
        public var blendMode: BlendMode
        public var blurSize: UInt64
    }

    /// A gradient overlay's two colors, opacity and blend mode.
    public struct GradientOverlay: Sendable, Equatable, Codable {
        @CodableCGColor public var topColor: CGColor?
        @CodableCGColor public var bottomColor: CGColor?
        public var opacity: Double
        public var blendMode: BlendMode
    }

    /// A second drop shadow's color, blur, spread, distance and angle.
    public struct ExtraShadow: Sendable, Equatable, Codable {
        @CodableCGColor public var color: CGColor?
        public var opacity: Double
        public var blurSize: UInt64
        public var spread: UInt64
        public var distance: UInt64
        public var angle: Int16
    }

    /// A hue and saturation shift's tint color, angle and width.
    ///
    /// `width` is the band the shift spans, in the same units as `angle`.
    public struct HueSaturation: Sendable, Equatable, Codable {
        @CodableCGColor public var color: CGColor?
        public var angle: Int16
        public var width: Int16

        /// Whether the system swaps ``color`` for the accent color when it draws the effect.
        public var isTintable: Bool
    }

}


// MARK: - Blend Mode

extension RenditionEffect {

    /// How an effect composites over what's beneath it: CoreUI's `CUIEffectBlendMode`.
    ///
    /// Not ``Rendition/Attributes/BlendMode``: only the Porter-Duff modes keep their `CGBlendMode` numbers,
    /// the rest are stored as Photoshop keys, and several have no `CGBlendMode` equivalent.
    /// ``sourceOver`` and ``normal`` draw the same, and stay apart so an edit writes back what it read.
    public enum BlendMode: RawRepresentable, Codable, Hashable, CustomStringConvertible, Sendable {
        case normal
        case dissolve
        case passThrough
        case darken
        case multiply
        case colorBurn
        case linearBurn
        case darkerColor
        case plusDarker
        case lighten
        case screen
        case colorDodge
        case linearDodge
        case lighterColor
        case plusLighter
        case overlay
        case softLight
        case hardLight
        case vividLight
        case linearLight
        case pinLight
        case hardMix
        case difference
        case exclusion
        case subtract
        case divide
        case hue
        case saturation
        case color
        case luminosity
        case vibrantColorMultiply
        case vibrantColorSourceOver
        case sourceOver
        case clear
        case copy
        case sourceIn
        case sourceOut
        case sourceAtop
        case destinationOver
        case destinationIn
        case destinationOut
        case destinationAtop
        case xor

        /// A value CoreUI doesn't name, carried so an edit writes back what it read.
        case unknown(UInt32)


        // MARK: -

        /// Every named mode, organized into groups for displaying in a menu.
        ///
        /// An empty heading is a group that stands without one.
        public static let grouped: [(title: String, options: [BlendMode])] = [
            ("", [.normal, .dissolve, .passThrough]),
            ("Darker", [.darken, .multiply, .colorBurn, .linearBurn, .darkerColor, .plusDarker]),
            ("Lighter", [.lighten, .screen, .colorDodge, .linearDodge, .lighterColor, .plusLighter]),
            ("Contrast", [.overlay, .hardLight, .softLight, .vividLight, .linearLight, .pinLight, .hardMix]),
            ("Comparative", [.difference, .exclusion, .subtract, .divide]),
            ("Color", [.hue, .saturation, .color, .luminosity]),
            ("Vibrant", [.vibrantColorMultiply, .vibrantColorSourceOver]),
            ("Compositing", [
                .sourceOver, .clear, .copy, .sourceIn, .sourceOut, .sourceAtop,
                .destinationOver, .destinationIn, .destinationOut, .destinationAtop, .xor,
            ]),
        ]

        /// Wraps a stored value, keeping one CoreUI doesn't name as ``unknown(_:)``.
        public init(rawValue: UInt32) {
            self = Self.grouped.lazy.flatMap(\.options).first { $0.rawValue == rawValue } ?? .unknown(rawValue)
        }

        /// The value the preset stores.
        public var rawValue: UInt32 {
            switch self {
                case .sourceOver:             return 0
                case .clear:                  return 16
                case .copy:                   return 17
                case .sourceIn:               return 18
                case .sourceOut:              return 19
                case .sourceAtop:             return 20
                case .destinationOver:        return 21
                case .destinationIn:          return 22
                case .destinationOut:         return 23
                case .destinationAtop:        return 24
                case .xor:                    return 25
                case .plusDarker:             return 26
                case .plusLighter:            return 27
                case .normal:                 return "norm".fourCC
                case .dissolve:               return "diss".fourCC
                case .passThrough:            return "pass".fourCC
                case .darken:                 return "dark".fourCC
                case .multiply:               return "mul ".fourCC
                case .colorBurn:              return "idiv".fourCC
                case .linearBurn:             return "lbrn".fourCC
                case .darkerColor:            return "dkCl".fourCC
                case .lighten:                return "lite".fourCC
                case .screen:                 return "scrn".fourCC
                case .colorDodge:             return "div ".fourCC
                case .linearDodge:            return "lddg".fourCC
                case .lighterColor:           return "lgCl".fourCC
                case .overlay:                return "over".fourCC
                case .softLight:              return "sLit".fourCC
                case .hardLight:              return "hLit".fourCC
                case .vividLight:             return "vLit".fourCC
                case .linearLight:            return "lLit".fourCC
                case .pinLight:               return "pLit".fourCC
                case .hardMix:                return "hMix".fourCC
                case .difference:             return "diff".fourCC
                case .exclusion:              return "smud".fourCC
                case .subtract:               return "fsub".fourCC
                case .divide:                 return "fdiv".fourCC
                case .hue:                    return "hue ".fourCC
                case .saturation:             return "sat ".fourCC
                case .color:                  return "colr".fourCC
                case .luminosity:             return "lum ".fourCC
                case .vibrantColorMultiply:   return "vcmu".fourCC
                case .vibrantColorSourceOver: return "vcso".fourCC
                case .unknown(let value):     return value
            }
        }

        public var description: String {
            switch self {
                case .normal:                 return "Normal"
                case .dissolve:               return "Dissolve"
                case .passThrough:            return "Pass Through"
                case .darken:                 return "Darken"
                case .multiply:               return "Multiply"
                case .colorBurn:              return "Color Burn"
                case .linearBurn:             return "Linear Burn"
                case .darkerColor:            return "Darker Color"
                case .plusDarker:             return "Plus Darker"
                case .lighten:                return "Lighten"
                case .screen:                 return "Screen"
                case .colorDodge:             return "Color Dodge"
                case .linearDodge:            return "Linear Dodge"
                case .lighterColor:           return "Lighter Color"
                case .plusLighter:            return "Plus Lighter"
                case .overlay:                return "Overlay"
                case .softLight:              return "Soft Light"
                case .hardLight:              return "Hard Light"
                case .vividLight:             return "Vivid Light"
                case .linearLight:            return "Linear Light"
                case .pinLight:               return "Pin Light"
                case .hardMix:                return "Hard Mix"
                case .difference:             return "Difference"
                case .exclusion:              return "Exclusion"
                case .subtract:               return "Subtract"
                case .divide:                 return "Divide"
                case .hue:                    return "Hue"
                case .saturation:             return "Saturation"
                case .color:                  return "Color"
                case .luminosity:             return "Luminosity"
                case .vibrantColorMultiply:   return "Vibrant Multiply"
                case .vibrantColorSourceOver: return "Vibrant Source Over"
                case .sourceOver:             return "Source Over"
                case .clear:                  return "Clear"
                case .copy:                   return "Copy"
                case .sourceIn:               return "Source In"
                case .sourceOut:              return "Source Out"
                case .sourceAtop:             return "Source Atop"
                case .destinationOver:        return "Destination Over"
                case .destinationIn:          return "Destination In"
                case .destinationOut:         return "Destination Out"
                case .destinationAtop:        return "Destination Atop"
                case .xor:                    return "XOR"
                case .unknown(let value):     return "Blend \(value.fourCC ?? String(value))"
            }
        }
    }

}


// MARK: - Kind

extension RenditionEffect {

    /// The effects a preset can hold, without their settings.
    ///
    /// Ordered the way Photoshop's Layer Style dialog lists them: what draws inside the shape, then outside it, then the two opacities.
    public enum Kind: CaseIterable, Sendable {
        case bevelEmboss
        case innerShadow
        case innerGlow
        case colorOverlay
        case gradientOverlay
        case hueSaturation
        case outerGlow
        case dropShadow
        case extraShadow
        case shapeOpacity
        case outputOpacity

        public var title: String {
            switch self {
                case .bevelEmboss: return "Bevel and Emboss"
                case .innerShadow: return "Inner Shadow"
                case .innerGlow: return "Inner Glow"
                case .colorOverlay: return "Color Fill"
                case .gradientOverlay: return "Gradient Fill"
                case .hueSaturation: return "Hue/Saturation"
                case .outerGlow: return "Outer Glow"
                case .dropShadow: return "Drop Shadow"
                case .extraShadow: return "Extra Shadow"
                case .shapeOpacity: return "Shape Opacity"
                case .outputOpacity: return "Output Opacity"
            }
        }

        /// A new effect of this kind at Photoshop's defaults.
        public var defaultEffect: RenditionEffect {
            let black = CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1)
            let white = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)

            // Sizes are scaled down from Photoshop's: presets draw on small UI text, where its 5px glow would swamp the glyphs
            switch self {
                case .bevelEmboss:
                    return .bevelEmboss(BevelEmboss(
                        style: .inner,
                        blurSize: 1,
                        softenSize: 0,
                        highlightColor: white,
                        highlightOpacity: 0.75,
                        shadowColor: black,
                        shadowOpacity: 0.75
                    ))

                case .innerShadow:
                    return .innerShadow(InnerShadow(
                        color: black,
                        opacity: 0.75,
                        blendMode: .multiply,
                        blurSize: 1,
                        distance: 1,
                        angle: 90
                    ))

                case .innerGlow:
                    return .innerGlow(InnerGlow(color: white, opacity: 0.75, blendMode: .screen, blurSize: 2))

                case .colorOverlay:
                    return .colorOverlay(ColorOverlay(color: black, opacity: 1, blendMode: .sourceOver, isTintable: false))

                case .gradientOverlay:
                    return .gradientOverlay(GradientOverlay(
                        topColor: white,
                        bottomColor: black,
                        opacity: 1,
                        blendMode: .sourceOver
                    ))

                case .hueSaturation:
                    return .hueSaturation(HueSaturation(color: black, angle: 0, width: 0, isTintable: false))

                case .outerGlow:
                    return .outerGlow(OuterGlow(
                        color: white,
                        opacity: 0.75,
                        blendMode: .screen,
                        blurSize: 2,
                        spread: 0
                    ))

                case .dropShadow:
                    return .dropShadow(DropShadow(
                        color: black,
                        opacity: 0.75,
                        blendMode: .multiply,
                        blurSize: 1,
                        spread: 0,
                        distance: 1,
                        angle: 90
                    ))

                case .extraShadow:
                    return .extraShadow(ExtraShadow(
                        color: black,
                        opacity: 0.5,
                        blurSize: 1,
                        spread: 0,
                        distance: 1,
                        angle: 90
                    ))

                case .shapeOpacity:
                    return .shapeOpacity(1)

                case .outputOpacity:
                    return .outputOpacity(1)
            }
        }
    }

}
