import CCoreUI
import CoreGraphics
import Foundation

enum PDFCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.pdf]


    // MARK: - Decode

    // CoreUI has no accessor for the payload alone: `data()` is nil here and `rawData()` aborts
    static func decode(_ context: DecodeContext) -> RenditionContent? {
        guard let data = context.record.rawData else { return nil }

        return .pdf(data)
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .pdf(let data) = context.content else {
            throw EditError(context.key, .unsupportedContent)
        }

        // A malformed blob would decode as unsupported on the next read, silently losing the asset
        guard let provider = CGDataProvider(data: data as CFData), CGPDFDocument(provider) != nil else {
            throw EditError(context.key, .invalidVectorData)
        }

        return try context.encoded(RawDataCodec.generator(for: data, context: context))
    }

}


// MARK: - Preview

extension PDFCodec: RenditionCodecPreview {

    static func preview(_ context: PreviewContext) -> CGImage? {
        guard case .pdf = context.content, let raw = context.raw else { return nil }

        switch context.size {
            case .natural(let scale):
                return raw.createImageFromPDFRendition(withScale: scale)

            case .pixels(let pixelSize):
                // Rasterized at the target size, not resampled up
                guard let natural = naturalSize(context.content, raw: raw), natural.width > 0 else {
                    return nil
                }
                return raw.createImageFromPDFRendition(withScale: pixelSize.width / natural.width)?
                    .resampled(to: pixelSize)

            case .points:
                return nil
        }
    }

    static func naturalSize(_ content: RenditionContent, raw: CUIThemeRendition?) -> CGSize? {
        guard case .pdf = content,
              let document = raw?.pdfDocument()?.takeUnretainedValue(),
              let page = document.page(at: 1)
                else { return nil }

        return page.getBoxRect(.artBox).size
    }

}


// MARK: - Export

extension PDFCodec: RenditionCodecExport {

    static func isExportable(_ content: RenditionContent) -> Bool { true }

    static func exportFileExtension(_ content: RenditionContent) -> String? { "pdf" }

    static func exportData(_ content: RenditionContent) throws(RenditionContent.ExportError) -> Data {
        guard case .pdf(let data) = content else { throw RenditionContent.ExportError.unsupported }
        return data
    }

}


// MARK: - Payload

extension PDFCodec: RenditionCodecPayload {

    static func payloadFingerprint(_ content: RenditionContent) -> Data? {
        guard case .pdf(let data) = content else { return nil }
        return data
    }

}
