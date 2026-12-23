extension Asset {

    /// Which type of `.xcassets` folder produced an asset.
    ///
    /// It belongs to the asset, not a rendition: a raster rendition of a `.symbolset` looks just like one of an `.imageset`.
    public enum Kind: Hashable, Sendable, CustomStringConvertible {

        /// An `.imageset`: one image at each scale, appearance and idiom it was authored for.
        case imageSet

        /// A `.symbolset`: an SF Symbol's glyphs, and any rasterized copies beside them.
        case symbolSet

        /// An `.appiconset`, `.sidebariconset` or other multisize icon set.
        case iconSet

        /// An Icon Composer icon: a classic icon set plus the stack renditions that hold its layers.
        case layeredIcon

        /// One layer group of a layered icon, stored as its own asset under a nested name such as `AppIcon/Group 2`.
        case iconGroup

        /// A `.imagestack`, the layered icon format tvOS and visionOS use.
        ///
        /// Unrelated to ``layeredIcon``.
        case imageStack

        /// A `.spriteatlas`.
        ///
        /// The sprites it packs are separate assets, each an ``imageSet``.
        case spriteAtlas

        /// A `.textureset`.
        case textureSet

        /// A `.cubetextureset`: one texture holding all six faces.
        case cubeTextureSet

        /// An `.arresourcegroup`, naming its reference images and objects.
        case arResourceGroup

        /// An `.arreferenceimage` of an AR resource group, filed under its own name.
        case arReferenceImage

        /// An `.arobject` of an AR resource group, filed under its own name.
        case arObject

        /// A `.dataset` or `.modelset`.
        ///
        /// `actool` stores a model set's file as plain data, typed by its extension, so the two can't be told apart:
        /// a `.dataset` holding an `.obj` compiles to the same record.
        case dataSet

        /// A 3D model: the asset rendition plus its meshes and submeshes.
        case model

        /// A `.colorset`.
        case colorSet

        /// A named gradient, which a layered icon's fills can reference.
        case gradient

        /// A named effect.
        case effect

        /// Artwork the system draws its controls with, looked up by element and part.
        case controlArt

        /// `actool` output with no authored source: the packed-atlas sheets.
        case synthesized

        /// The per-layer content of an image stack or layered icon:
        /// a separate asset the stack points at by reference, such as `AppIcon/Back/Content`.
        case layerContent

        /// An unrecognized composition, carrying the part values it was built from.
        case other(parts: Set<UInt16>)

        public var description: String {
            switch self {
                case .imageSet: return "Image Set"
                case .symbolSet: return "Symbol Set"
                case .iconSet: return "Icon Set"
                case .layeredIcon: return "Layered Icon"
                case .iconGroup: return "Icon Group"
                case .imageStack: return "Image Stack"
                case .spriteAtlas: return "Sprite Atlas"
                case .textureSet: return "Texture Set"
                case .cubeTextureSet: return "Cube Texture Set"
                case .arResourceGroup: return "AR Resource Group"
                case .arReferenceImage: return "AR Reference Image"
                case .arObject: return "AR Object"
                case .dataSet: return "Data Set"
                case .model: return "Model"
                case .colorSet: return "Color Set"
                case .gradient: return "Gradient"
                case .effect: return "Effect"
                case .layerContent: return "Layer Content"
                case .controlArt: return "Control Art"
                case .synthesized: return "Synthesized"
                case .other(let parts):
                    return "Other (\(parts.sorted().map(String.init).joined(separator: ", ")))"
            }
        }
    }

}


// MARK: - Derivation

extension Asset.Kind {

    private static let assetCatalogElements: Set<RenditionKey.Element> = [
        .namedElement, .groupedImages, .texture, .modelAsset,
    ]

    init(members: [Rendition], baseKey: RenditionKey, isProKit: Bool, isLayerContent: Bool) {
        guard !isProKit else {
            self = .controlArt
            return
        }

        let keys = members.isEmpty ? [baseKey] : members.map(\.key)

        // A sprite atlas owns the sheets it packs, so it has to be checked ahead of them
        guard !keys.contains(where: { $0.part == .packedContentsNames }) else {
            self = .spriteAtlas
            return
        }

        guard !keys.contains(where: { $0.element == .groupedImages }) else {
            self = .synthesized
            return
        }

        guard keys.contains(where: { $0.element.map(Self.assetCatalogElements.contains) ?? false }) else {
            self = .controlArt
            return
        }

        // Every member, since a layer's content can mix textures with plain images
        if keys.allSatisfy({ $0.element == .texture }) {
            self = members.contains(where: \.payloadInfo.isCubeMap) ? .cubeTextureSet : .textureSet
            return
        }

        if keys.allSatisfy({ $0.element == .modelAsset }) {
            self = .model
            return
        }

        // A data set and an AR reference image share an image set's part, so only content tells them apart
        if !members.isEmpty, members.allSatisfy({ [.rawData, .mica].contains($0.kind) }) {
            self = .dataSet
            return
        }

        if !members.isEmpty, members.allSatisfy({ $0.kind == .recognitionImage }) {
            self = .arReferenceImage
            return
        }

        // A texture's descriptor carries no part, so it says nothing about the asset around it
        var partKeys = keys
        if !members.isEmpty {
            partKeys = members.filter { $0.kind != .texture }.map(\.key)
        }

        let parts = Set(partKeys.map(\.part))

        let kind: Asset.Kind = switch parts {
            case [.artworkImage], [.vectorArtworkImage, .artworkImage]: .imageSet
            case [.vectorGlyph], [.vectorGlyph, .artworkImage]: .symbolSet
            case [.multisizeImagePart], [.multisizeImageSetPart, .multisizeImagePart]: .iconSet
            case [.iconLayerStack],
                 [.multisizeImagePart, .iconLayerStack],
                 [.multisizeImageSetPart, .multisizeImagePart, .iconLayerStack]: .layeredIcon
            case [.iconLayerStackGroup]: .iconGroup
            case [.artworkImage, .flattenedImage],
                 [.artworkImage, .flattenedImage, .radiosityImage]: .imageStack
            case [.recognitionGroup]: .arResourceGroup
            case [.recognitionObject]: .arObject
            case [.colorPart]: .colorSet
            case [.namedGradientPart]: .gradient
            case [.namedEffect],
                 [.imageEffect, .textEffect],
                 [.imageEffect], [.textEffect]: .effect
            default: .other(parts: Set(partKeys.map { $0[.part] }))
        }

        self = isLayerContent && kind == .imageSet ? .layerContent : kind
    }

}
