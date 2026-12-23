import CoreGraphics
import Foundation

/// The type-specific payload of a rendition.
///
/// Children referenced by other renditions, such as a multisize set's members or a layer stack's layers,
/// are held as ``RenditionKey`` references rather than nested values.
public enum RenditionContent {

    /// A bitmap, whether the record stores pixels or a whole image file standing in for them.
    case image(CGImage)

    /// A GPU texture decoded to a rasterized preview, with cubemap faces composited into one image.
    ///
    /// Separate from ``image(_:)`` because textures aren't editable as plain bitmaps.
    case texture(image: CGImage, info: RenditionTextureInfo)

    /// A flat color, with the system color it may be tied to.
    case color(RenditionColor)

    /// A PDF document's bytes.
    case pdf(Data)

    /// An SVG document.
    case svg(SVGDocument)

    /// An SF Symbol glyph: an SVG with its glyph metrics, and the form its payload is stored in.
    ///
    /// Writing it back with the other ``GlyphFormat`` converts the stored payload to that form.
    case vectorGlyph(SVGDocument, format: GlyphFormat)

    /// A layer stack or layer group, its layers held as references.
    case layerStack(RenditionLayerStack)

    /// The index of a multisize image set, one entry per size.
    ///
    /// The images are separate renditions, which ``Catalog/multisizeMembers(of:)`` lists.
    case multisizeImageSet(entries: [MultisizeImageSetEntry])

    /// An ordered list of names referencing other assets in the same catalog.
    ///
    /// Carries no displayable content of its own.
    case nameContent(names: [String])

    /// An alias onto the rendition under this key, which holds the content.
    ///
    /// The keys agree on everything but the aliased element, and the target may itself be an alias.
    case internalLink(RenditionKey)

    /// One member of a packed image atlas: pixels borrowed from a shared sheet, plus the rect they were borrowed from.
    case packedImage(RenditionPackedImage)

    /// Content delivered separately, via an on-demand resource asset pack.
    case externalLink(assetPackIdentifier: String?, tags: [String])

    /// A rendition thinned out of this catalog, whose record stays so its name and key still resolve.
    case thinningPlaceholder

    /// A compiled Core Animation archive.
    ///
    /// Kept apart from ``rawData(_:)`` since it previews as a layer tree.
    case mica(Data)

    /// Bytes handed through as they are.
    ///
    /// Their type is ``Rendition/Attributes/utiType``.
    case rawData(Data)

    /// A scanned `.arobject`, with the version and origin its record keeps alongside it.
    case recognitionObject(RenditionRecognitionObject)

    /// A Photoshop-style gradient with its own baked stops.
    case gradient(RenditionPSDGradient)

    /// A gradient whose stops name catalog colors, resolved once the whole catalog is decoded.
    case namedColorGradient(RenditionNamedGradient)

    /// A recipe of Photoshop-style layer effects, in the order the preset stores them.
    case effect([RenditionEffect])

    /// A named text style: font, size range, scaling and alignment.
    ///
    /// Empty for a style the catalog couldn't look up.
    case textStyle(RenditionTextStyle)

    /// The root of a model, its meshes held as references.
    case modelAsset(RenditionModelAsset)

    /// One mesh of a model: vertex buffers, its submeshes held as references.
    case modelMesh(RenditionModelMesh)

    /// One submesh of a model: an index buffer and a material.
    case modelSubmesh(RenditionModelSubmesh)

    /// A record of an unmodeled kind, or one whose payload couldn't be read.
    case unsupported(reason: String)

    init(_ context: DecodeContext) {
        let kind = context.rendition.kind

        guard let codec = RenditionCodecRegistry.codec(for: kind) else {
            self = .unsupported(reason: "No codec reads layout \(context.record.header.layout)")
            return
        }
        guard let content = codec.decode(context) else {
            CatalogLog.decode.error("\(context.name, privacy: .public): \(kind.description, privacy: .public) decode returned nil")
            self = .unsupported(reason: "The \(kind.description) payload couldn't be read")
            return
        }

        self = content
    }

}


// MARK: - Payload

extension RenditionContent {

    /// The pixels this content holds, or nil for content with none of its own, such as a vector or a color.
    ///
    /// ``Catalog/image(of:scale:)`` rasterizes vector content too.
    public var rasterImage: CGImage? {
        switch self {
            case .image(let image): return image
            case .texture(let image, _): return image
            case .packedImage(let link): return link.image
            default: return nil
        }
    }

    var baseKind: Rendition.Kind {
        switch self {
            case .image: return .image
            case .packedImage: return .packedImage
            case .texture: return .texture
            case .color: return .color
            case .pdf: return .pdf
            case .svg: return .svg
            case .vectorGlyph: return .vectorGlyph
            case .layerStack: return .layerStack
            case .multisizeImageSet: return .multisizeImageSet
            case .nameContent: return .nameContent
            case .internalLink: return .internalLink
            case .externalLink: return .externalLink
            case .mica: return .mica
            case .rawData: return .rawData
            case .recognitionObject: return .recognitionObject
            case .gradient: return .gradient
            case .namedColorGradient: return .namedColorGradient
            case .effect: return .effect
            case .textStyle: return .textStyle
            case .modelAsset: return .modelAsset
            case .modelMesh: return .modelMesh
            case .modelSubmesh: return .modelSubmesh
            case .thinningPlaceholder: return .thinningPlaceholder
            case .unsupported: return .unsupported
        }
    }

    var payloadFingerprint: Data? {
        RenditionCodecRegistry.payloadCodec(for: self)?.payloadFingerprint(self)
    }

}
