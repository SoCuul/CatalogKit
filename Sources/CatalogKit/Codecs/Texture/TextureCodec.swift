import CCoreUI
import CoreGraphics
import Foundation

enum TextureCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.texture, .textureImage]

    static let requiresThemeStore = true

    static let supportsEncoding = false


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        guard context.rendition.kind == .textureImage else { return content(of: context.raw, level: 0) }

        // A slice's own CoreUI object has no decoder, so it reads through its container
        for container in context.catalog.renditions(of: .texture) {
            guard let raw = context.catalog.coreUIRendition(of: container.key),
                  let levels = raw.mipLevels() as? [CUIRenditionKey]
                    else { continue }

            for (level, key) in levels.enumerated() {
                guard context.format.key([KeyToken](keyList: key.keyList())) == context.key else { continue }

                return content(of: raw, level: UInt64(level))
            }
        }

        return nil
    }

    private static func content(of raw: CUIThemeRendition, level: UInt64) -> RenditionContent? {
        guard let source = TextureSource(raw), let image = source.image(atLevel: level) else { return nil }
        return .texture(image: image, info: source.info(atLevel: level))
    }

}


// MARK: - Export

extension TextureCodec: RenditionCodecExport {

    static func isExportable(_ content: RenditionContent) -> Bool { true }

    static func exportFileExtension(_ content: RenditionContent) -> String? { "png" }

    static func exportData(_ content: RenditionContent) throws(RenditionContent.ExportError) -> Data {
        guard case .texture(let image, _) = content else { throw .unsupported }

        return try image.pngData()
    }

}


// MARK: - Payload

extension TextureCodec: RenditionCodecPayload {

    static func payloadFingerprint(_ content: RenditionContent) -> Data? {
        content.rasterImage?.dataProvider?.data as Data?
    }

}
