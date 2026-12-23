import CCoreUI
import CoreGraphics

/// One layer of a layer stack: a reference to the rendition holding its content, where it sits, and how it composites.
///
/// A layered icon's layers also carry its Liquid Glass material: blur, specular, shadow, translucency and refraction.
/// Those read as zero on other stacks and where CoreUI predates them, which ``CoreUICompatibility`` reports.
public struct RenditionLayerReference: Hashable, Sendable {

    static let materialFeature = "Liquid glass icon stacks & gradients"

    private static let refractionFeature = "Liquid glass refraction and specular placement"

    /// Where the layer sits within the stack, in points from the top-left.
    ///
    /// Empty for a layer that fills the stack.
    public var frame: CGRect

    /// The authoring-time name, which isn't written back: a layer is identified by its reference key.
    public var layerName: String?

    /// How opaque the layer composites, 0 to 1.
    public var opacity: Double

    /// The compositing mode as stored. See ``blendMode``.
    public var rawBlendMode: Int

    /// The key of the rendition holding the layer's content, as authored.
    ///
    /// It usually leaves the variant attributes unset.
    /// ``Catalog/targets(of:in:)`` gives the rendition it lands on.
    public var referenceKey: RenditionKey?

    /// Whether the frame is authored rather than derived from the child content.
    public var fixedFrame: Bool

    /// A generator-time hint that the layer may be stored without alpha.
    ///
    /// Not written back.
    public var makeOpaqueIfPossible = false

    /// How much the glass blurs what sits behind the layer.
    public var blurStrength: Double = 0

    /// The name of the color or gradient filling the layer's shape, or nil for none.
    ///
    /// Read it through ``fillName``, which also falls back to ``colorName``.
    public var gradientOrColorName: String?

    /// An older spelling of the fill name.
    ///
    /// Not written back: the two share one on-disk field, which ``fillName`` reads from either.
    public var colorName: String?

    /// Whether liquid glass effects are enabled for the layer.
    public var hasLightingEffects = false

    /// Whether the glass shows a specular highlight.
    public var hasSpecular = false

    /// Whether the specular is gathered per element of the group rather than over the whole.
    public var gathersSpecularByElement = false

    /// The shadow style as stored. See ``shadowStyle``.
    public var rawShadowStyle = 0

    /// How opaque the layer's shadow is, 0 to 2.
    public var shadowOpacity: Double = 0

    /// How much of what's behind shows through the glass, 0 to 1.
    public var translucency: Double = 0

    /// How strongly the glass bends what's behind it, -1 to 1.
    public var refractionStrength: Double = 0

    /// How thick the refracting glass is, 0 to 1.
    public var refractionHeight: Double = 0

    /// Where the specular sits as stored. See ``specularPlacement``.
    public var rawSpecularPlacement = 0

    /// The name of the color or gradient filling this layer's shape, whichever field holds it.
    ///
    /// Nil for a layer with no fill.
    public var fillName: String? {
        [gradientOrColorName, colorName].compactMap { $0 }.first { !$0.isEmpty }
    }

    /// Whether any layered-icon material property is set.
    public var hasIconMaterial: Bool {
        blurStrength != 0 || fillName != nil
            || hasLightingEffects || hasSpecular || gathersSpecularByElement
            || rawShadowStyle != 0 || shadowOpacity != 0 || translucency != 0
            || refractionStrength != 0 || refractionHeight != 0 || rawSpecularPlacement != 0
    }

    /// The shadow the layer's glass casts, or nil for a value with no case.
    public var shadowStyle: ShadowStyle? { ShadowStyle(rawValue: rawShadowStyle) }

    /// Whether the specular is gathered per element or over the whole group.
    public var specularMode: SpecularMode { gathersSpecularByElement ? .individual : .combined }

    /// Where the specular sits, or nil for a value with no case.
    public var specularPlacement: SpecularPlacement? { SpecularPlacement(rawValue: rawSpecularPlacement) }

    /// The specular highlight as one value: off, or on at a placement.
    ///
    /// Setting ``Specular-swift.enum/off`` clears ``hasSpecular`` and leaves ``rawSpecularPlacement`` as it was.
    public var specular: Specular {
        get { hasSpecular ? .on(rawPlacement: rawSpecularPlacement) : .off }
        set {
            switch newValue {
                case .off:
                    hasSpecular = false

                case .on(let rawPlacement):
                    hasSpecular = true
                    rawSpecularPlacement = rawPlacement
            }
        }
    }

    /// How the layer composites onto the ones below it.
    public var blendMode: Rendition.Attributes.BlendMode { .init(rawValue: Int32(rawBlendMode)) }

    public init(
        frame: CGRect = .zero,
        layerName: String? = nil,
        opacity: Double = 1,
        blendMode: Int = 0,
        referenceKey: RenditionKey? = nil,
        fixedFrame: Bool = false,
        gradientOrColorName: String? = nil
    ) {
        self.frame = frame
        self.layerName = layerName
        self.opacity = opacity
        self.rawBlendMode = blendMode
        self.referenceKey = referenceKey
        self.fixedFrame = fixedFrame
        self.gradientOrColorName = gradientOrColorName
    }

    init(_ reference: CUIRenditionLayerReference, format: RenditionKey.Format) {
        self.init(
            frame: reference.frame,
            layerName: reference.layerName,
            opacity: reference.opacity,
            blendMode: Int(reference.blendMode),
            referenceKey: reference.referenceKey.map { format.key([KeyToken](keyList: $0.keyList())) },
            fixedFrame: reference.fixedFrame
        )
        makeOpaqueIfPossible = reference.makeOpaqueIfPossible

        guard #available(macOS 26.0, *) else { return }

        blurStrength = Double(reference.blurStrength)
        // A record CoreUI wrote stores no fill as an empty name
        gradientOrColorName = reference.gradientOrColorName.flatMap { $0.isEmpty ? nil : $0 }
        colorName = reference.colorName.flatMap { $0.isEmpty ? nil : $0 }
        hasLightingEffects = reference.hasLightingEffects
        hasSpecular = reference.hasSpecular
        gathersSpecularByElement = reference.gathersSpecularByElement
        rawShadowStyle = Int(reference.shadowStyle)
        shadowOpacity = reference.shadowOpacity
        translucency = reference.translucency

        guard #available(macOS 27.0, *) else {
            // Only a layered icon's layer has materials, so only then could it be missing these
            if hasIconMaterial {
                CoreUICompatibility.shared.reportMissing(Self.refractionFeature)
            }
            return
        }

        refractionStrength = reference.refractionStrength
        refractionHeight = reference.refractionHeight
        rawSpecularPlacement = Int(reference.specularPlacement)
    }

    func cuiReference(format: RenditionKey.Format) -> CUIRenditionLayerReference? {
        let reference = CUIRenditionLayerReference()
        reference.frame = frame
        reference.opacity = opacity
        reference.blendMode = Int32(rawBlendMode)
        reference.fixedFrame = fixedFrame
        reference.referenceKey = referenceKey.map { key in
            format.tokens(key).withKeyList { CUIRenditionKey(keyList: $0) }
        }

        guard hasIconMaterial else { return reference }
        guard #available(macOS 26.0, *) else {
            CoreUICompatibility.shared.reportMissing(Self.materialFeature)
            return nil
        }

        reference.blurStrength = Float(blurStrength)
        reference.gradientOrColorName = gradientOrColorName ?? colorName
        reference.hasLightingEffects = hasLightingEffects
        reference.hasSpecular = hasSpecular
        reference.gathersSpecularByElement = gathersSpecularByElement
        reference.shadowStyle = Int64(rawShadowStyle)
        reference.shadowOpacity = shadowOpacity
        reference.translucency = translucency

        guard refractionStrength != 0 || refractionHeight != 0 || rawSpecularPlacement != 0 else { return reference }
        guard #available(macOS 27.0, *) else {
            CoreUICompatibility.shared.reportMissing(Self.refractionFeature)
            return nil
        }

        reference.refractionStrength = refractionStrength
        reference.refractionHeight = refractionHeight
        reference.specularPlacement = Int64(rawSpecularPlacement)
        return reference
    }

}


// MARK: - Material Enums

extension RenditionLayerReference {

    /// The shadows a layer's glass can cast.
    public enum ShadowStyle: Int, CaseIterable, Hashable, Sendable, CustomStringConvertible {
        case none = 0
        case automatic = 1
        case vibrant = 2
        case neutral = 3

        public var description: String {
            switch self {
                case .none: return "None"
                case .automatic: return "Automatic"
                case .vibrant: return "Vibrant"
                case .neutral: return "Neutral"
            }
        }
    }

    /// Whether a group's specular is gathered per element or over the whole.
    public enum SpecularMode: Hashable, Sendable, CustomStringConvertible {
        case individual
        case combined

        public var description: String {
            switch self {
                case .individual: return "Individual"
                case .combined: return "Combined"
            }
        }
    }

    /// Where the glass's specular highlight sits against the layer's edge.
    public enum SpecularPlacement: Int, CaseIterable, Hashable, Sendable, CustomStringConvertible {
        case automatic = 0
        case inside = 1
        case outside = 2

        public var description: String {
            switch self {
                case .automatic: return "Automatic"
                case .inside: return "Inside"
                case .outside: return "Outside"
            }
        }
    }

    /// Whether the glass shows a specular highlight, and where it sits.
    public enum Specular: Hashable, Sendable, CaseIterable, CustomStringConvertible {
        /// No specular highlight.
        case off

        /// A specular highlight at a placement, as stored.
        ///
        /// A value with no ``SpecularPlacement-swift.enum`` case is kept as is.
        case on(rawPlacement: Int)

        /// Off, then on at each named placement.
        public static var allCases: [Specular] {
            [.off] + SpecularPlacement.allCases.map { .on(rawPlacement: $0.rawValue) }
        }

        public var description: String {
            switch self {
                case .off: return "Off"
                case .on(let rawPlacement): return SpecularPlacement(rawValue: rawPlacement)?.description ?? "\(rawPlacement)"
            }
        }
    }

}
