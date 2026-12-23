/// What a record stores, according to its `layout` field: a bitmap and how it is cut up, or one of the other record classes.
public enum CSILayout: Hashable, Sendable {

    /// Pixels, cut into pieces by the given mode.
    case sliced(SlicingMode)

    case gradient
    case effect

    /// A PDF or an SVG, told apart by the pixel format.
    case vector

    case rawData
    case externalLink
    case layerStack
    case internalLink

    /// The shared sheet of a packed image atlas.
    case assetPack

    case namedContents
    case thinningPlaceholder
    case texture
    case textureImage
    case color
    case multisizeImageSet
    case modelAsset
    case modelMesh
    case recognitionGroup
    case recognitionObject
    case textStyle
    case modelSubMesh
    case vectorGlyph
    case solidLayerStack
    case iconLayerStack
    case iconLayerGroup
    case namedGradient
    case binaryVectorGlyph

    /// Reads the value a record stores, failing for one no record class or slicing mode has.
    public init?(rawValue: UInt16) {
        if let mode = SlicingMode(rawValue: rawValue) ?? SlicingMode(bareType: rawValue) {
            self = .sliced(mode)
            return
        }

        switch rawValue {
            case 6: self = .gradient
            case 7: self = .effect
            case 9: self = .vector
            case 1000: self = .rawData
            case 1001: self = .externalLink
            case 1002: self = .layerStack
            case 1003: self = .internalLink
            case 1004: self = .assetPack
            case 1005: self = .namedContents
            case 1006: self = .thinningPlaceholder
            case 1007: self = .texture
            case 1008: self = .textureImage
            case 1009: self = .color
            case 1010: self = .multisizeImageSet
            case 1011: self = .modelAsset
            case 1012: self = .modelMesh
            case 1013: self = .recognitionGroup
            case 1014: self = .recognitionObject
            case 1015: self = .textStyle
            case 1016: self = .modelSubMesh
            case 1017: self = .vectorGlyph
            case 1018: self = .solidLayerStack
            case 1019: self = .iconLayerStack
            case 1020: self = .iconLayerGroup
            case 1021: self = .namedGradient
            case 1022: self = .binaryVectorGlyph
            default: return nil
        }
    }

    /// The value a record stores for this layout.
    public var rawValue: UInt16 {
        switch self {
            case .sliced(let mode): return mode.rawValue
            case .gradient: return 6
            case .effect: return 7
            case .vector: return 9
            case .rawData: return 1000
            case .externalLink: return 1001
            case .layerStack: return 1002
            case .internalLink: return 1003
            case .assetPack: return 1004
            case .namedContents: return 1005
            case .thinningPlaceholder: return 1006
            case .texture: return 1007
            case .textureImage: return 1008
            case .color: return 1009
            case .multisizeImageSet: return 1010
            case .modelAsset: return 1011
            case .modelMesh: return 1012
            case .recognitionGroup: return 1013
            case .recognitionObject: return 1014
            case .textStyle: return 1015
            case .modelSubMesh: return 1016
            case .vectorGlyph: return 1017
            case .solidLayerStack: return 1018
            case .iconLayerStack: return 1019
            case .iconLayerGroup: return 1020
            case .namedGradient: return 1021
            case .binaryVectorGlyph: return 1022
        }
    }

    /// How the pixels are cut up, or nil for a record that isn't a bitmap.
    public var slicingMode: SlicingMode? {
        guard case .sliced(let mode) = self else { return nil }

        return mode
    }

}


// MARK: - SlicingMode

/// How a bitmap is cut into pieces, and how the stretchable ones fill their space.
public enum SlicingMode: UInt16, Hashable, CaseIterable, Sendable {

    case onePartFixedSize = 10
    case onePartTile = 11
    case onePartScale = 12

    case threePartHorizontalTile = 20
    case threePartHorizontalScale = 21
    case threePartHorizontalUniform = 22
    case threePartVerticalTile = 23
    case threePartVerticalScale = 24
    case threePartVerticalUniform = 25

    case ninePartTile = 30
    case ninePartScale = 31
    case ninePartHorizontalUniformVerticalScale = 32
    case ninePartHorizontalScaleVerticalUniform = 33

    /// Nine parts with the center left empty.
    case ninePartEdgesOnly = 34

    /// Any number of pieces, given by the stored rects.
    case manyPart = 40

    case animationFilmstrip = 50

    init?(bareType: UInt16) {
        switch bareType {
            case 0: self = .onePartFixedSize
            case 1: self = .threePartHorizontalTile
            case 2: self = .threePartVerticalTile
            case 3: self = .ninePartTile
            case 5: self = .manyPart
            default: return nil
        }
    }

    /// The modes sharing this one's piece count, differing only in how the stretchable pieces fill their space:
    /// the choices a resizing-mode picker may offer.
    ///
    /// Empty where there is nothing to choose between.
    public var resizingModes: [SlicingMode] {
        switch self {
            case .onePartFixedSize, .onePartTile, .onePartScale:
                return [.onePartFixedSize, .onePartTile, .onePartScale]

            case .threePartHorizontalTile, .threePartHorizontalScale, .threePartHorizontalUniform:
                return [.threePartHorizontalTile, .threePartHorizontalScale, .threePartHorizontalUniform]

            case .threePartVerticalTile, .threePartVerticalScale, .threePartVerticalUniform:
                return [.threePartVerticalTile, .threePartVerticalScale, .threePartVerticalUniform]

            case .ninePartTile, .ninePartScale, .ninePartEdgesOnly,
                 .ninePartHorizontalUniformVerticalScale, .ninePartHorizontalScaleVerticalUniform:
                return [
                    .ninePartTile,
                    .ninePartScale,
                    .ninePartHorizontalUniformVerticalScale,
                    .ninePartHorizontalScaleVerticalUniform,
                    .ninePartEdgesOnly,
                ]

            case .manyPart, .animationFilmstrip:
                return []
        }
    }

    /// How many slices an image of this layout is cut into: 1, 3 or 9.
    public var sliceCount: Int {
        switch self {
            case .onePartFixedSize, .onePartTile, .onePartScale, .manyPart, .animationFilmstrip:
                return 1

            case .threePartHorizontalTile, .threePartHorizontalScale, .threePartHorizontalUniform,
                 .threePartVerticalTile, .threePartVerticalScale, .threePartVerticalUniform:
                return 3

            case .ninePartTile, .ninePartScale, .ninePartEdgesOnly,
                 .ninePartHorizontalUniformVerticalScale, .ninePartHorizontalScaleVerticalUniform:
                return 9
        }
    }

}
