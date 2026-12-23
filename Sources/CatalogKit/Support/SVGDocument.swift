import CCoreSVG
import CCoreUI
import CoreGraphics
import Foundation

// Always own a reference: borrowing a rendition's document crashes once the rendition frees it
/// An SVG document, parsed and drawn by CoreSVG.
public final class SVGDocument {

    private typealias GlyphParser = @convention(c) (CFData) -> CGSVGDocumentRef?


    // MARK: -

    // CoreUI's parser for `BVG ` glyph bytes, called directly so a glyph can wait until it's drawn
    private static let glyphParser: GlyphParser? = dlsym(
        UnsafeMutableRawPointer(bitPattern: -2),  // RTLD_DEFAULT
        "CUICreateVectorGlyphSVGDocumentFromData"
    ).map { unsafeBitCast($0, to: GlyphParser.self) }

    /// Metrics describing this document as a vector glyph, if it was authored as one.
    public var glyphMetrics: GlyphMetrics?

    /// The exact bytes this document was decoded from, when read out of a catalog.
    ///
    /// Not necessarily SVG text: glyphs are commonly stored in a compact binary form,
    /// and an untouched document is written back verbatim rather than converted to XML.
    public var originalData: Data?

    /// The layout of the record the original data came from, which tells you what form those bytes are in.
    public var originalLayout: CSILayout?

    private let lock = NSLock()
    private var parsed: CGSVGDocumentRef?
    private var unparsedGlyph: Data?

    var doc: CGSVGDocumentRef? {
        lock.lock()
        defer { lock.unlock() }

        if let glyph = unparsedGlyph {
            unparsedGlyph = nil
            parsed = Self.glyphParser?(glyph as CFData)
        }
        return parsed
    }

    /// The size of the document's canvas.
    public var canvasSize: CGSize {
        guard let doc else { return .zero }

        return CGSVGDocumentGetCanvasSize(doc)
    }

    /// This document serialized as SVG text, or nil if CoreSVG declines.
    public var data: Data? {
        let buffer = NSMutableData()
        guard let doc, CGSVGDocumentWriteToData(doc, buffer as CFMutableData, nil) != 0 else { return nil }
        return buffer as Data
    }


    // MARK: - Lifecycle

    init(owning doc: CGSVGDocumentRef) {
        parsed = doc
    }

    init(retaining doc: CGSVGDocumentRef) {
        CGSVGDocumentRetain(doc)
        parsed = doc
    }

    init?(binaryGlyph data: Data) {
        guard Self.glyphParser != nil else { return nil }
        unparsedGlyph = data
    }

    /// Parses SVG bytes, or nil when CoreSVG can't read them as a document.
    public convenience init?(data: Data) {
        guard let doc = CGSVGDocumentCreateFromData(data as CFData, nil) else { return nil }
        self.init(owning: doc)
    }

    /// Parses SVG text, or nil when CoreSVG can't read it as a document.
    public convenience init?(string: String) {
        guard let data = string.data(using: .utf8) else { return nil }
        self.init(data: data)
    }

    /// Reads the SVG file at `fileURL`.
    ///
    /// - Throws: ``Error/invalidData`` if the file isn't an SVG CoreSVG can parse, or the error `Data(contentsOf:)` raises if it can't be read.
    public convenience init(fileURL: URL) throws {
        let data = try Data(contentsOf: fileURL)
        guard let doc = CGSVGDocumentCreateFromData(data as CFData, nil) else {
            throw Error.invalidData
        }

        self.init(owning: doc)
    }

    deinit {
        if let parsed { CGSVGDocumentRelease(parsed) }
    }


    // MARK: - Drawing

    /// Draws the document into the given context.
    public func draw(in context: CGContext) {
        guard let doc else { return }
        CGContextDrawSVGDocument(context, doc)
    }

    /// Rasterizes this document at its canvas size multiplied by `scale`.
    ///
    /// - Returns: Nil for a document with an empty canvas.
    public func cgImage(scale: CGFloat = 1) -> CGImage? {
        cgImage(pixelSize: CGSize(width: canvasSize.width * scale, height: canvasSize.height * scale))
    }

    /// Rasterizes this document at exactly `pixelSize`.
    ///
    /// - Returns: Nil for a document with an empty canvas.
    public func cgImage(pixelSize: CGSize) -> CGImage? {
        cgImage(pixelSize: pixelSize, drawing: draw(in:))
    }

    func cgImage(pixelSize: CGSize, drawing draw: (CGContext) -> Void) -> CGImage? {
        let canvas = canvasSize
        guard canvas.width > 0,
              canvas.height > 0,
              let context = CGContext.bitmap(width: Int(ceil(pixelSize.width)),
                                             height: Int(ceil(pixelSize.height)),
                                             colorSpace: CGColorSpaceCreateDeviceRGB())
                else { return nil }

        context.scaleBy(x: pixelSize.width / canvas.width, y: pixelSize.height / canvas.height)
        draw(context)
        return context.makeImage()
    }


    // MARK: - Writing

    /// Writes this document to `url` as an SVG file.
    ///
    /// - Throws: ``Error/invalidData`` if CoreSVG declines to serialize the document, or the file can't be written.
    public func write(to url: URL) throws(Error) {
        // CoreSVG's own file writer reports success for a file it never made
        guard let data, (try? data.write(to: url)) != nil else {
            throw Error.invalidData
        }
    }

}


// MARK: - Error

extension SVGDocument {
    /// An error reading or writing an SVG file.
    public enum Error: Swift.Error {
        /// CoreSVG couldn't parse the file, or declined to serialize the document.
        case invalidData
    }
}


// MARK: - Glyph Metrics

extension SVGDocument {

    /// Text-alignment insets for a vector glyph, in its own coordinate space.
    public struct AlignmentRectInsets: Hashable, Sendable {
        /// Inset from the top edge of the canvas.
        public var top: Double
        /// Inset from the left edge of the canvas.
        public var left: Double
        /// Inset from the bottom edge of the canvas.
        public var bottom: Double
        /// Inset from the right edge of the canvas.
        public var right: Double
    }

    /// Metrics CoreUI attaches to vector glyphs beyond their canvas size.
    public struct GlyphMetrics: Hashable, Sendable {

        /// The distance from the bottom of the canvas to the glyph's baseline.
        public var baseline: Double

        /// The distance from the baseline to the top of capital letters.
        public var capLine: Double

        /// The point size this glyph was designed for.
        public var referencePointSize: Double

        /// Additional point sizes this glyph has bespoke designs for.
        public var availableSizes: [Double]

        /// What text baseline alignment should measure against, in the glyph's own space.
        public var alignmentRectInsets: AlignmentRectInsets

        /// The template format version this glyph was authored against.
        public var templateVersion: Double

        /// Whether CoreUI interpolates between the available sizes, rather than drawing one of them as is.
        public var isInterpolatable: Bool

        /// How the glyph is colored when drawn. See ``renderingMode``.
        public var rawRenderingMode: Int64

        /// Whether the glyph carries per-layer multicolor artwork.
        public var containsMulticolorLayers: Bool

        /// Whether the glyph carries hierarchical (opacity-tiered) layers.
        public var containsHierarchicalLayers: Bool

        /// How the glyph is colored when drawn, or nil for an unrecognized value.
        public var renderingMode: RenderingMode? { RenderingMode(rawValue: rawRenderingMode) }

        init?(_ rendition: CUIThemeRendition, record: CSIRecord?) {
            let referencePointSize = rendition.vectorGlyphReferencePointSize()
            guard referencePointSize > 0 else { return nil }

            self.referencePointSize = referencePointSize
            baseline = rendition.vectorGlyphBaseline()
            capLine = rendition.vectorGlyphCapLine()
            availableSizes = (rendition.vectorGlyphAvailableSizes() as? [NSNumber])?.map(\.doubleValue) ?? []

            let insets = rendition.vectorGlyphAlignmentRectInsets()
            alignmentRectInsets = AlignmentRectInsets(top: insets.top, left: insets.left, bottom: insets.bottom, right: insets.right)
            templateVersion = Double(rendition.vectorGlyphTemplateVersion())
            isInterpolatable = rendition.isInterpolatable()

            // Read off the record: CoreUI only has accessors for these from macOS 13
            let layerInfo = record?.glyphLayerInfo ?? (renderingMode: 0, multicolor: true, hierarchical: true)
            rawRenderingMode = layerInfo.renderingMode
            containsMulticolorLayers = layerInfo.multicolor
            containsHierarchicalLayers = layerInfo.hierarchical
        }

    }

}


// MARK: - Rendering Mode

extension SVGDocument.GlyphMetrics {

    /// Apple's `kCoreThemeVectorGlyphRenderingMode*`, in CoreUI's own numbering.
    public enum RenderingMode: Int64, Hashable, Sendable, CustomStringConvertible {
        case automatic = 0
        case template = 1
        case multicolor = 2
        case hierarchical = 3
        case palette = 4

        public var description: String {
            switch self {
                case .automatic: return "Automatic"
                case .template: return "Template"
                case .multicolor: return "Multicolor"
                case .hierarchical: return "Hierarchical"
                case .palette: return "Palette"
            }
        }
    }

}
