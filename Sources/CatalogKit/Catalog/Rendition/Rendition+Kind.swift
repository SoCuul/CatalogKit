extension Rendition {

    /// What a rendition holds. See ``Rendition/kind``.
    public enum Kind: Hashable, Sendable, CaseIterable, CustomStringConvertible {

        /// A bitmap, whether the record stores pixels or a whole image file standing in for them.
        case image

        /// One member of a packed image atlas.
        case packedImage

        /// The shared sheet the members of a packed image atlas crop from.
        case atlasSheet

        /// One size of an app icon set.
        case icon

        /// The index of an ICNS-style image set.
        case multisizeImageSet

        /// A PDF document.
        case pdf

        /// An SVG document.
        case svg

        /// An SF Symbol glyph.
        case vectorGlyph

        /// A flat color.
        case color

        /// A gradient whose stops name catalog colors.
        case namedColorGradient

        /// A layer stack or layer group, a parallax stack or a macOS 26 layered icon.
        case layerStack

        /// A GPU texture, with the mip levels it is built from.
        case texture

        /// The pixels of one mip level of a texture.
        case textureImage

        /// The root of a ModelIO model.
        case modelAsset

        /// One mesh of a ModelIO model.
        case modelMesh

        /// One submesh of a ModelIO model.
        case modelSubmesh

        /// An ARKit reference image: a bitmap carrying a physical size.
        case recognitionImage

        /// An ARKit recognition object: a scanned `.arobject`.
        case recognitionObject

        /// An AR resource group, naming its reference images and objects.
        case recognitionGroup

        /// A compiled CoreAnimation archive (CAAR).
        case mica

        /// Bytes handed through as they are, with whatever type the record gave them.
        case rawData

        /// An alias onto another rendition.
        case internalLink

        /// A reference to an On-Demand Resources asset pack outside the catalog.
        case externalLink

        /// An ordered list of other assets' names, such as a packed atlas's member list.
        case nameContent

        /// A Photoshop-style gradient with its own baked stops.
        case gradient

        /// A recipe of Photoshop-style layer effects.
        case effect

        /// A named text style.
        case textStyle

        /// A record app thinning emptied, leaving only its name and key.
        case thinningPlaceholder

        /// A record with an unrecognized layout.
        case unsupported

        /// Whether the kind is a structural container with no displayable content of its own.
        public var isContainer: Bool {
            switch self {
                case .multisizeImageSet, .internalLink, .externalLink, .nameContent: return true
                default: return false
            }
        }

        /// Whether the kind stores a reference to its payload rather than the payload itself:
        /// a packed member's rect in its sheet, an external link's file on disk.
        public var isLink: Bool {
            switch self {
                case .packedImage, .internalLink, .externalLink: return true
                default: return false
            }
        }

        /// Whether the kind is a bitmap image, including packed members and the sheets that hold them.
        public var isImageLike: Bool {
            switch self {
                case .image, .packedImage, .atlasSheet, .icon, .recognitionImage: return true
                default: return false
            }
        }

        /// Whether the kind is a GPU texture, or one of the images it's built from.
        public var isTexture: Bool { self == .texture || self == .textureImage }

        /// Whether what the kind stores decodes to pixels: a bitmap or a texture.
        public var hasPixels: Bool { isImageLike || isTexture }

        /// Whether the kind stores vector art rather than pixels.
        public var isVector: Bool {
            switch self {
                case .pdf, .svg, .vectorGlyph: return true
                default: return false
            }
        }

        /// Whether the kind is a flat color or gradient, which is what a layer's fill can name.
        public var isFill: Bool {
            switch self {
                case .color, .namedColorGradient, .gradient: return true
                default: return false
            }
        }

        public var description: String {
            switch self {
                case .image: return "Image"
                case .packedImage: return "Packed Image"
                case .atlasSheet: return "Image Atlas"
                case .icon: return "Icon"
                case .multisizeImageSet: return "Multisize Image Set"
                case .pdf: return "PDF"
                case .svg: return "SVG"
                case .vectorGlyph: return "Symbol"
                case .color: return "Color"
                case .namedColorGradient: return "Named Gradient"
                case .layerStack: return "Layer Stack"
                case .texture: return "Texture"
                case .textureImage: return "Texture Image"
                case .modelAsset: return "Model"
                case .modelMesh: return "Model Mesh"
                case .modelSubmesh: return "Model Submesh"
                case .recognitionImage: return "Recognition Image"
                case .recognitionObject: return "Recognition Object"
                case .recognitionGroup: return "Recognition Group"
                case .mica: return "Mica"
                case .rawData: return "Raw Data"
                case .internalLink: return "Internal Link"
                case .externalLink: return "External Link"
                case .nameContent: return "Name Content"
                case .gradient: return "Gradient"
                case .effect: return "Effect"
                case .textStyle: return "Text Style"
                case .thinningPlaceholder: return "Thinning Placeholder"
                case .unsupported: return "Unsupported"
            }
        }
    }

}


// MARK: - Derivation

extension Rendition.Kind {

    struct Context {

        var isProKit: Bool

        var linkTargetLayout: CSILayout?
    }

    init(record: CSIRecord, key: RenditionKey, context: Context) {
        guard let layout = CSILayout(rawValue: record.header.layout) else {
            self = .unsupported
            return
        }

        let element = context.isProKit ? nil : key.element
        let part = context.isProKit ? nil : key.part

        switch layout {
            case .sliced:
                if element == .namedElement, part == .multisizeImagePart {
                    self = .icon
                }
                else if element == .groupedImages {
                    self = .atlasSheet
                }
                else {
                    self = record.hasPhysicalSize ? .recognitionImage : .image
                }

            case .vector:
                switch Rendition.PayloadInfo.PixelFormat(rawValue: record.header.pixelFormat) {
                    case .pdf: self = .pdf
                    case .svg: self = .svg
                    default: self = .unsupported
                }

            case .rawData: self = record.holdsMicaArchive ? .mica : .rawData
            case .internalLink: self = context.linkTargetLayout == .assetPack ? .packedImage : .internalLink
            case .namedContents: self = part == .recognitionGroup ? .recognitionGroup : .nameContent
            case .layerStack, .solidLayerStack, .iconLayerStack, .iconLayerGroup: self = .layerStack
            case .vectorGlyph, .binaryVectorGlyph: self = .vectorGlyph
            case .gradient: self = .gradient
            case .effect: self = .effect
            case .externalLink: self = .externalLink
            case .assetPack: self = .atlasSheet
            case .thinningPlaceholder: self = .thinningPlaceholder
            case .texture: self = .texture
            case .textureImage: self = .textureImage
            case .color: self = .color
            case .multisizeImageSet: self = .multisizeImageSet
            case .modelAsset: self = .modelAsset
            case .modelMesh: self = .modelMesh
            case .modelSubMesh: self = .modelSubmesh
            case .recognitionGroup: self = .recognitionGroup
            case .recognitionObject: self = .recognitionObject
            case .textStyle: self = .textStyle
            case .namedGradient: self = .namedColorGradient
        }
    }

}
