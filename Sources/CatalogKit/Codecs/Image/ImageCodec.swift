import CCoreUI
import CoreGraphics
import Foundation

enum ImageCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.image, .atlasSheet, .icon, .recognitionImage]

    // A `CGImage` carries no orientation of its own, so new artwork is stored the right way up
    private static let uprightOrientation = Int32(Rendition.PayloadInfo.Orientation.normal.rawValue)


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        guard let image = context.raw.uncroppedImage()?.takeUnretainedValue() else { return nil }
        return .image(image)
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .image(let image) = context.content else {
            throw EditError(context.key, .unsupportedContent)
        }

        if case .image(let stored) = context.original, stored.hasSamePixels(as: image) {
            return EncodeResult(writes: [])
        }

        // A member crops by the frame it stores, which a smaller sheet could leave off its edge
        let members = packedMembers(of: context)
        let bounds = CGRect(x: 0, y: 0, width: image.width, height: image.height)
        for member in members {
            guard let frame = context.catalog.record(of: member)?.linkedFrame, !bounds.contains(frame) else { continue }

            throw EditError(context.key, .sheetTooSmall)
        }

        // A record holding a whole image file gets one back, since pixels would be several times the size
        if let claimed = ImageContainer(pixelFormat: context.rendition.payloadInfo.namedPixelFormat) {
            guard let data = containerFile(image, claimed, context) else {
                throw EditError(context.key, .unsupportedContent)
            }

            let generator = RawDataCodec.generator(for: data, context: context, compress: false)
            // Slice geometry and metrics ride beside the payload, so rebuilding the record drops them
            generator.applyStoredGeometry(containerGeometry(for: image, context: context))
            generator.applyCommon(rendition: context.rendition, stored: context.record)
            generator.exifOrientation = uprightOrientation

            guard let record = generator.record(preserving: context.record, attributes: context.rendition.attributes) else {
                throw EditError(context.key, .failedToEncode)
            }

            return EncodeResult(record: record, key: context.key)
        }

        let record = try record(
            image: image,
            rendition: context.rendition,
            raw: context.raw,
            stored: context.record,
            canvasSize: CGSize(width: image.width, height: image.height),
            isReplacement: true
        )

        return EncodeResult(
            writes: [EncodeResult.Write(key: context.key, record: record)],
            invalidates: members
        )
    }

    private static func packedMembers(of context: EncodeContext) -> [RenditionKey] {
        guard context.rendition.kind == .atlasSheet else { return [] }

        var members: [RenditionKey] = []
        for referrer in context.catalog.referrers(of: context.key) where referrer.kind == .packedImage {
            members.append(referrer.key)
        }

        return members
    }

    static func record(
        image: CGImage,
        rendition: Rendition,
        raw: CUIThemeRendition,
        stored: CSIRecord,
        canvasSize: CGSize,
        isReplacement: Bool = false
    ) throws(EditError) -> CSIRecord {
        func build(straightAlpha: Bool) throws(EditError) -> CSIRecord {
            try record(
                image: image,
                rendition: rendition,
                raw: raw,
                stored: stored,
                canvasSize: canvasSize,
                isReplacement: isReplacement,
                straightAlpha: straightAlpha
            )
        }
        func isUncompressedGray(_ record: CSIRecord) -> Bool {
            let written = Rendition.PayloadInfo(record)
            return written.namedPixelFormat == .grayAlpha8 && written.compression == .uncompressed
        }

        // CoreUI reads gray it left uncompressed as straight alpha, and gray it compressed as premultiplied
        let premultiplied = try build(straightAlpha: false)
        guard isUncompressedGray(premultiplied) else { return premultiplied }

        // Straight bytes that CoreUI then chose to compress would be read as premultiplied, so neither record is right
        let straight = try build(straightAlpha: true)
        guard isUncompressedGray(straight) else { throw EditError(rendition.key, .failedToEncode) }

        return straight
    }

    private static func record(
        image: CGImage,
        rendition: Rendition,
        raw: CUIThemeRendition,
        stored: CSIRecord,
        canvasSize: CGSize,
        isReplacement: Bool,
        straightAlpha: Bool
    ) throws(EditError) -> CSIRecord {
        let geometry = rendition.attributes.geometry.scaled(from: raw.unslicedSize(), to: canvasSize)

        let format = pixelFormat(for: image)
        let colorSpace = colorSpace(for: image, format: format)
        let wrapper = bitmapWrapper(size: canvasSize, format: format, colorSpace: colorSpace)
        let generator = CSIGenerator(
            canvasSize: canvasSize,
            sliceCount: UInt32(geometry.slicing.sliceCount),
            layout: Int16(truncatingIfNeeded: stored.header.layout)
        )

        // Read when the wrapper makes its context: an opaque source is stored without alpha
        wrapper.setSourceAlphaInfo(image.alphaInfo.rawValue)

        if !writePixelsVerbatim(image, into: wrapper, canvasSize: canvasSize, straightAlpha: straightAlpha) {
            let context = wrapper.bitmapContext()?.takeUnretainedValue()
            context?.draw(image, in: CGRect(origin: .zero, size: canvasSize))

            if straightAlpha, let context, context.bitsPerPixel == 16, let pixels = context.data {
                unpremultiplyGray(pixels.assumingMemoryBound(to: UInt8.self), count: context.bytesPerRow * context.height)
            }
        }

        // Set before `addBitmap`, where CoreUI reads them. The deepmap and palette codecs only store sRGB,
        // and the palette and blurred ones don't hold half-float pixels.
        let compression = rendition.payloadInfo.compression
        let losesPixels = format == .rgbw ? compression == .paletteImage || compression == .blurred : colorSpace == .displayP3
        if !losesPixels { generator.applyCompressionPermissions(rendition: rendition) }

        generator.addBitmap(wrapper)
        generator.applyGeometry(geometry, canvasSize: canvasSize)
        generator.applyLayerReferences(from: raw)
        generator.applyCommon(rendition: rendition, stored: stored)
        generator.colorSpaceID = Int16(truncatingIfNeeded: colorSpace.rawValue)
        if isReplacement { generator.exifOrientation = uprightOrientation }

        guard let record = generator.record(preserving: stored, attributes: rendition.attributes, geometry: geometry) else {
            throw EditError(rendition.key, .failedToEncode)
        }

        return record
    }

    static func storedCanvas(of raw: CUIThemeRendition, image: CGImage) -> CGSize {
        let stored = raw.unslicedSize()
        guard stored.width <= 0 || stored.height <= 0 else { return stored }

        return CGSize(width: image.width, height: image.height)
    }

    private static func containerGeometry(for image: CGImage, context: EncodeContext) -> RenditionGeometry {
        let geometry = context.rendition.attributes.geometry
        guard case .image(let stored) = context.original else { return geometry }

        return geometry.scaled(
            from: CGSize(width: stored.width, height: stored.height),
            to: CGSize(width: image.width, height: image.height)
        )
    }

    private static func containerFile(
        _ image: CGImage,
        _ claimed: ImageContainer,
        _ context: EncodeContext
    ) -> Data? {
        let stored = context.record.rawDataBlock.flatMap { ImageContainer(file: $0.data) }

        return (stored ?? claimed).encode(image, budget: context.rendition.sizeOnDisk)
    }

    private static func writePixelsVerbatim(
        _ image: CGImage,
        into wrapper: CSIBitmapWrapper,
        canvasSize: CGSize,
        straightAlpha: Bool
    ) -> Bool {
        // Only an image that already is the canvas can be copied. A sliced or resized one is drawn.
        guard wrapper.pixelFormat == Rendition.PayloadInfo.PixelFormat.grayAlpha8.rawValue,
              CGFloat(image.width) == canvasSize.width, CGFloat(image.height) == canvasSize.height,
              let source = image.dataProvider?.data as Data?,
              source.count == image.bytesPerRow * image.height,
              var pixels = wrapperBytes(for: image, source)
        else { return false }

        if straightAlpha, image.alphaInfo == .premultipliedLast {
            pixels.withUnsafeMutableBytes {
                guard let bytes = $0.bindMemory(to: UInt8.self).baseAddress else { return }
                unpremultiplyGray(bytes, count: $0.count)
            }
        }

        // `rowbytes` has no setter and starts at 0, where CoreUI aborts on `pixelData`
        (wrapper as NSObject).setValue(image.bytesPerRow, forKey: "rowbytes")
        guard Int(wrapper.rowbytes) == image.bytesPerRow else { return false }

        wrapper.pixelData = pixels

        return true
    }

    // Pairs of gray then alpha. Rounded to the nearest, which is the gray that premultiplies back to the one stored
    private static func unpremultiplyGray(_ pixels: UnsafeMutablePointer<UInt8>, count: Int) {
        for offset in stride(from: 0, to: count - 1, by: 2) {
            let alpha = Int(pixels[offset + 1])
            guard alpha > 0, alpha < 255 else { continue }

            pixels[offset] = UInt8(min((Int(pixels[offset]) * 255 + alpha / 2) / alpha, 255))
        }
    }

    private static func wrapperBytes(for image: CGImage, _ source: Data) -> Data? {
        guard image.bitsPerPixel == 16, image.bitsPerComponent == 8 else { return nil }

        // Alpha has to be in the last slot, in the byte order CoreGraphics hands back by default
        switch image.alphaInfo {
            case .premultipliedLast, .last, .noneSkipLast, .none: break
            default: return nil
        }
        let order = image.bitmapInfo.intersection(.byteOrderMask)
        guard order == CGBitmapInfo(rawValue: 0) || order == .byteOrder16Big else { return nil }

        return source
    }

    private static func pixelFormat(for image: CGImage) -> Rendition.PayloadInfo.PixelFormat {
        if image.colorSpace?.model == .monochrome { return .grayAlpha8 }

        // An 8-bit record would drop half of what a deep image holds
        return image.bitsPerComponent > 15 ? .rgbw : .argb
    }

    private static func colorSpace(
        for image: CGImage,
        format: Rendition.PayloadInfo.PixelFormat
    ) -> Rendition.PayloadInfo.ColorSpace {
        if format == .grayAlpha8 { return .grayGamma22 }

        // The only space CoreUI makes a half-float context for, and wide enough for any gamut
        if format == .rgbw { return .extendedRangeSRGB }
        if image.colorSpace?.isWideGamutRGB == true { return .displayP3 }

        // Never unspecified: CoreUI draws one in sRGB but reads it back as Generic RGB
        return .sRGB
    }

    private static func bitmapWrapper(
        size: CGSize,
        format: Rendition.PayloadInfo.PixelFormat,
        colorSpace: Rendition.PayloadInfo.ColorSpace
    ) -> CSIBitmapWrapper {
        func wrapper(_ format: Rendition.PayloadInfo.PixelFormat) -> CSIBitmapWrapper {
            let wrapper = CSIBitmapWrapper(
                pixelWidth: UInt32(size.width),
                pixelHeight: UInt32(size.height)
            )
            wrapper.pixelFormat = format.rawValue

            // Only read by the first `bitmapContext`, and has no public setter
            (wrapper as NSObject).setValue(colorSpace.rawValue, forKey: "colorSpaceID")
            return wrapper
        }

        let stored = wrapper(format)
        guard stored.bitmapContext() == nil else { return stored }

        return wrapper(.argb)
    }

}


// MARK: - Export

extension ImageCodec: RenditionCodecExport {

    static func isExportable(_ content: RenditionContent) -> Bool { true }

    static func exportFileExtension(_ content: RenditionContent) -> String? { "png" }

    static func exportData(_ content: RenditionContent) throws(RenditionContent.ExportError) -> Data {
        guard case .image(let image) = content else { throw .unsupported }

        return try image.pngData()
    }

}


// MARK: - Payload

extension ImageCodec: RenditionCodecPayload {

    static func payloadFingerprint(_ content: RenditionContent) -> Data? {
        content.rasterImage?.dataProvider?.data as Data?
    }

}
