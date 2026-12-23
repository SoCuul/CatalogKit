import CCoreUI
import CoreGraphics
import Foundation

enum VectorCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.svg, .vectorGlyph]


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        // Read before `svgDocument`, which frees the backing store as it parses
        let originalData = context.raw.rawData()
        let originalLayout = CSILayout(rawValue: context.record.header.layout)

        let document: SVGDocument
        if originalLayout == .binaryVectorGlyph,
           let originalData,
           let deferred = SVGDocument(binaryGlyph: originalData)
        {
            document = deferred
        }
        else {
            guard let svg = context.raw.svgDocument() else { return nil }
            // Our own reference: a commit can swap the rendition out, and the old one frees the document
            document = SVGDocument(retaining: svg)
        }
        document.glyphMetrics = SVGDocument.GlyphMetrics(context.raw, record: context.record)
        document.originalData = originalData
        document.originalLayout = originalLayout

        // The layout rather than the class: glyphs only got a class of their own in macOS 27
        switch originalLayout {
            case .vectorGlyph: return .vectorGlyph(document, format: .xml)
            case .binaryVectorGlyph: return .vectorGlyph(document, format: .binary)
            default: return .svg(document)
        }
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        let document: SVGDocument
        let layout: UInt16
        switch context.content {
            case .svg(let doc):
                document = doc
                layout = context.record.header.layout
            case .vectorGlyph(let doc, let format):
                document = doc
                layout = format.layout.rawValue
            default:
                throw EditError(context.key, .unsupportedContent)
        }

        let original: SVGDocument?
        switch context.original {
            case .svg(let doc), .vectorGlyph(let doc, _): original = doc
            default: original = nil
        }

        // The stored bytes can only go back under the layout they were read with
        let unedited = document.originalData == original?.originalData && document.originalLayout?.rawValue == layout

        let data: Data

        if unedited, let originalData = document.originalData {
            data = originalData
        }
        else if layout == CSILayout.binaryVectorGlyph.rawValue {
            // CoreSVG only writes XML, which CoreUI can't read under a binary layout
            guard let encoded = BinaryVectorGlyphEncoder.encode(document) else {
                throw EditError(context.key, .binaryGlyphEncoderUnavailable)
            }

            // The encoder drops arcs and the view box origin without failing
            guard SVGDocument(binaryGlyph: encoded)?.hasSameArtwork(as: document) == true else {
                throw EditError(context.key, .binaryGlyphLosesArtwork)
            }

            data = encoded
        }
        else {
            guard let reserialized = document.data else {
                throw EditError(context.key, .invalidVectorData)
            }
            data = reserialized
        }

        let generator = RawDataCodec.generator(for: data, context: context, layout: Int16(truncatingIfNeeded: layout))

        // Metrics live in the record, not the data, and bare SVG artwork takes the original's
        guard let metrics = document.glyphMetrics ?? original?.glyphMetrics else {
            return try context.encoded(generator)
        }

        generator.applyGlyphMetrics(metrics)
        return try context.encoded(generator) { record in
            record.glyphLayerInfo = (
                metrics.rawRenderingMode,
                metrics.containsMulticolorLayers,
                metrics.containsHierarchicalLayers,
            )
        }
    }

}


// MARK: - Preview

extension VectorCodec: RenditionCodecPreview {

    static func preview(_ context: PreviewContext) -> CGImage? {
        guard let document = context.content.svgDocument else { return nil }

        let pixelSize: CGSize
        switch context.size {
            case .natural(let scale): pixelSize = document.canvasSize.applying(CGAffineTransform(scaleX: scale, y: scale))
            case .pixels(let size): pixelSize = size
            case .points: return nil
        }

        guard case .vectorGlyph = context.content else { return document.cgImage(pixelSize: pixelSize) }

        // A glyph's paths only add up to the symbol through their layer annotations
        return document.cgImage(pixelSize: pixelSize) { bitmap in
            bitmap.setFillColor(gray: 0, alpha: 1)
            document.drawMonochromeSymbol(in: bitmap)
        }
    }

    static func naturalSize(_ content: RenditionContent, raw: CUIThemeRendition?) -> CGSize? {
        content.svgDocument?.canvasSize
    }

}


// MARK: - Export

extension VectorCodec: RenditionCodecExport {

    static func isExportable(_ content: RenditionContent) -> Bool { true }

    static func exportFileExtension(_ content: RenditionContent) -> String? { "svg" }

    static func exportData(_ content: RenditionContent) throws(RenditionContent.ExportError) -> Data {
        guard let data = content.svgDocument?.data else { throw .failedToEncode }

        return data
    }

}


// MARK: - Payload

extension VectorCodec: RenditionCodecPayload {

    static func payloadFingerprint(_ content: RenditionContent) -> Data? {
        content.svgDocument?.data
    }

}
