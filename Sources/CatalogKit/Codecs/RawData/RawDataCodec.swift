import CCoreUI
import CQuartzCore
import CoreGraphics
import Foundation

enum RawDataCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.mica, .rawData]


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        guard let data = context.raw.data() as? Data else { return nil }

        return context.rendition.kind == .mica ? .mica(data) : .rawData(data)
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard let data = context.content.rawPayload else {
            throw EditError(context.key, .unsupportedContent)
        }

        return try context.encoded(generator(for: data, context: context))
    }

    static func generator(
        for data: Data,
        context: EncodeContext,
        layout: Int16? = nil,
        compress: Bool = true
    ) -> CSIGenerator {
        let generator = CSIGenerator(
            rawData: data,
            pixelFormat: context.rendition.payloadInfo.pixelFormat,
            layout: layout ?? Int16(truncatingIfNeeded: context.record.header.layout)
        )

        guard compress else { return generator }

        // Raw data is stored verbatim unless a codec is named, and lossless is the only one honored
        generator.compressionType = CSICompressionIntent.lossless.rawValue

        return generator
    }

}


// MARK: - Export

extension RawDataCodec: RenditionCodecExport {

    static func isExportable(_ content: RenditionContent) -> Bool {
        content.rawPayload != nil
    }

    static func exportFileExtension(_ content: RenditionContent) -> String? {
        guard let data = content.rawPayload else { return nil }
        if case .mica = content { return "caar" }

        return imageExtension(for: data)
    }

    static func exportData(_ content: RenditionContent) throws(RenditionContent.ExportError) -> Data {
        guard let data = content.rawPayload else {
            throw RenditionContent.ExportError.unsupported
        }
        return data
    }

}


// MARK: - Payload

extension RawDataCodec: RenditionCodecPayload {

    static func payloadFingerprint(_ content: RenditionContent) -> Data? {
        content.rawPayload
    }

}


// MARK: - Preview

extension RawDataCodec: RenditionCodecPreview {

    static func preview(_ context: PreviewContext) -> CGImage? {
        guard case .natural = context.size, let archive = context.content.micaArchive else { return nil }
        return archive.rootLayer.toCGImage(geometryFlipped: archive.isGeometryFlipped)
    }

    static func naturalSize(_ content: RenditionContent, raw: CUIThemeRendition?) -> CGSize? {
        content.micaRootLayer?.bounds.size
    }

}


// MARK: - Mica Rendering

private extension CALayer {

    func toCGImage(geometryFlipped: Bool) -> CGImage? {
        let size = bounds.integral.size
        guard let ctx = CGContext.bitmap(size: size, colorSpace: CGColorSpaceCreateDeviceRGB())
                else { return nil }

        if geometryFlipped {
            ctx.translateBy(x: 0, y: size.height)
            ctx.scaleBy(x: 1, y: -1)
        }

        render(in: ctx)
        return ctx.makeImage()
    }

}
