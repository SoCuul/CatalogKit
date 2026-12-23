import Foundation

enum RenditionCodecRegistry {

    static let all: [any RenditionCodec.Type] = [
        ImageCodec.self,
        PackedImageCodec.self,
        TextureCodec.self,
        ColorCodec.self,
        GradientCodec.self,
        NamedColorGradientCodec.self,
        PDFCodec.self,
        VectorCodec.self,
        LayerStackCodec.self,
        RawDataCodec.self,
        RecognitionObjectCodec.self,
        NameContentCodec.self,
        MultisizeImageSetCodec.self,
        ExternalLinkCodec.self,
        ThinningPlaceholderCodec.self,
        EffectCodec.self,
        TextStyleCodec.self,
        ModelCodec.self,
    ]

    private static let byKind: [Rendition.Kind: any RenditionCodec.Type] = {
        var map: [Rendition.Kind: any RenditionCodec.Type] = [:]
        for codec in all {
            for kind in codec.kinds {
                assert(map[kind] == nil, "\(kind) is claimed by two codecs")
                map[kind] = codec
            }
        }

        let unclaimed = Rendition.Kind.allCases.filter { map[$0] == nil && $0 != .unsupported }
        assert(unclaimed.isEmpty, "no codec claims \(unclaimed)")

        return map
    }()


    // MARK: - Lookup

    static func codec(for kind: Rendition.Kind) -> (any RenditionCodec.Type)? {
        byKind[kind]
    }

    static func codec(for content: RenditionContent) -> (any RenditionCodec.Type)? {
        byKind[content.baseKind]
    }

    static func payloadCodec(for content: RenditionContent) -> (any RenditionCodecPayload.Type)? {
        codec(for: content) as? any RenditionCodecPayload.Type
    }

    static func exportCodec(for content: RenditionContent) -> (any RenditionCodecExport.Type)? {
        codec(for: content) as? any RenditionCodecExport.Type
    }

}
