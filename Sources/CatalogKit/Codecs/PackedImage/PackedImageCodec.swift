import CCoreUI
import CoreGraphics
import Foundation

enum PackedImageCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.packedImage, .internalLink]


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        guard let target = context.record.linkedKey else { return nil }

        let targetKey = context.format.key(target)

        // An alias that isn't an atlas member stores nothing but its target
        guard let frame = context.record.linkedFrame,
              let image = context.catalog.image(ofPackedMember: context.key)
                else { return .internalLink(targetKey) }

        return .packedImage(RenditionPackedImage(image: image, target: targetKey, frameInTarget: frame))
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        if let unresolved = try unresolvedLink(context) { return unresolved }

        let (link, newImage) = try replacement(in: context)
        let sheet = try sheet(for: link, in: context)

        if let repointed = try repointed(link, in: context, sheet: sheet.image) { return repointed }

        // The slot already holds these pixels, and patching them in again would only wear them
        if case .packedImage(let original) = context.original, original.image.hasSamePixels(as: newImage) {
            return EncodeResult(writes: [ownRecord(context)], invalidates: [])
        }

        // The other members crop from the same sheet, so their content changes too and their slots must survive
        var siblings: [RenditionKey] = []
        var siblingFrames: [CGRect] = []
        for sibling in context.catalog.referrers(of: link.target) where sibling.kind == .packedImage {
            guard sibling.key != context.key,
                  let frame = context.catalog.record(of: sibling.key)?.linkedFrame
                    else { continue }

            siblings.append(sibling.key)
            siblingFrames.append(frame)
        }

        // Record first, since CoreUI's object for a member still has the trim from before a reframe
        let alphaCrop = context.record.alphaCroppedFrame ?? (
            uncroppedSize: context.raw.originalUncroppedSize(),
            croppedRect: context.raw.alphaCroppedRect()
        )

        // The sheet stores only the alpha-trimmed sprite, not its padded canvas
        let trimmed = try trimmedForPacking(
            newImage,
            alphaCroppedRect: alphaCrop.croppedRect,
            originalUncroppedSize: alphaCrop.uncroppedSize,
            frame: link.frameInTarget,
            key: context.key
        )

        let patched = try patch(
            sheet: sheet.image,
            replacing: link.frameInTarget,
            with: trimmed,
            avoiding: siblingFrames,
            key: context.key
        )

        let sheetRecord = try ImageCodec.record(
            image: patched,
            rendition: sheet.rendition,
            raw: sheet.raw,
            stored: sheet.record,
            canvasSize: ImageCodec.storedCanvas(of: sheet.raw, image: patched)
        )

        return EncodeResult(
            writes: [
                EncodeResult.Write(key: sheet.rendition.key, record: sheetRecord),
                ownRecord(context),
            ],
            invalidates: siblings + [sheet.rendition.key]
        )
    }

    private static func unresolvedLink(_ context: EncodeContext) throws(EditError) -> EncodeResult? {
        guard case .internalLink(let target) = context.content else { return nil }
        guard case .internalLink(let original) = context.original else {
            throw EditError(context.key, .unsupportedContent)
        }

        var record = context.record
        if target != original {
            guard context.catalog.renditions[target] != nil else {
                throw EditError(context.key, .linkTargetNotFound)
            }

            record.linkedKey = context.format.tokens(target)
        }
        record.attributes = context.rendition.attributes

        return EncodeResult(record: record, key: context.key)
    }

    private static func repointed(
        _ link: RenditionPackedImage,
        in context: EncodeContext,
        sheet: CGImage
    ) throws(EditError) -> EncodeResult? {
        guard case .packedImage(let original) = context.original,
              link.frameInTarget != original.frameInTarget || link.target != original.target
                else { return nil }

        let bounds = CGRect(x: 0, y: 0, width: sheet.width, height: sheet.height)
        guard bounds.contains(link.frameInTarget) else {
            throw EditError(context.key, .frameOutsideSheet)
        }

        var record = context.record
        var attributes = context.rendition.attributes

        // Slice and metrics rects measure against the crop, so they only move when it's resized
        if link.frameInTarget != original.frameInTarget {
            attributes.geometry = attributes.geometry.resized(to: link.frameInTarget.size)
            record.alphaCroppedFrame = record.alphaCroppedFrame.map {
                resizedAlphaCrop($0, to: link.frameInTarget.size)
            }
        }

        record.attributes = attributes
        record.linkedFrame = link.frameInTarget
        record.linkedKey = context.format.tokens(link.target)

        return EncodeResult(record: record, key: context.key)
    }

    private static func resizedAlphaCrop(
        _ crop: (uncroppedSize: CGSize, croppedRect: CGRect),
        to size: CGSize
    ) -> (uncroppedSize: CGSize, croppedRect: CGRect) {
        let trailing = CGSize(
            width: max(crop.uncroppedSize.width - crop.croppedRect.maxX, 0),
            height: max(crop.uncroppedSize.height - crop.croppedRect.maxY, 0)
        )

        return (
            CGSize(
                width: crop.croppedRect.minX + size.width + trailing.width,
                height: crop.croppedRect.minY + size.height + trailing.height
            ),
            CGRect(origin: crop.croppedRect.origin, size: size)
        )
    }

    private static func ownRecord(_ context: EncodeContext) -> EncodeResult.Write {
        var record = context.record
        record.attributes = context.rendition.attributes

        return EncodeResult.Write(key: context.key, record: record)
    }

    private static func replacement(
        in context: EncodeContext
    ) throws(EditError) -> (link: RenditionPackedImage, image: CGImage) {
        switch context.content {
            case .packedImage(let link):
                return (link, link.image)

            case .image(let replacement):
                guard case .packedImage(let link) = context.original else {
                    throw EditError(context.key, .unsupportedContent)
                }

                return (link, replacement)

            default:
                throw EditError(context.key, .unsupportedContent)
        }
    }

    private static func sheet(
        for link: RenditionPackedImage,
        in context: EncodeContext
    ) throws(EditError) -> (rendition: Rendition, raw: CUIThemeRendition, record: CSIRecord, image: CGImage) {
        guard let rendition = context.catalog.renditions[link.target] else {
            throw EditError(context.key, .linkTargetNotFound)
        }

        // Read from the record rather than the theme store, which compacts the whole catalog to see an earlier edit
        guard let record = context.catalog.record(of: link.target),
              let raw = context.catalog.coreUIRendition(reading: record.bytes(), key: link.target),
              case .image(let image) = try? context.catalog.content(of: link.target)
                else { throw EditError(context.key, .unsupportedContent) }

        return (rendition, raw, record, image)
    }

    private static func trimmedForPacking(
        _ image: CGImage,
        alphaCroppedRect: CGRect,
        originalUncroppedSize: CGSize,
        frame: CGRect,
        key: RenditionKey
    ) throws(EditError) -> CGImage {
        if abs(CGFloat(image.width) - frame.width) < 1, abs(CGFloat(image.height) - frame.height) < 1 {
            return image
        }
        guard originalUncroppedSize.width > 0, originalUncroppedSize.height > 0 else { return image }

        let scaleX = CGFloat(image.width) / originalUncroppedSize.width
        let scaleY = CGFloat(image.height) / originalUncroppedSize.height
        let scaledTrim = CGRect(
            x: alphaCroppedRect.minX * scaleX,
            y: alphaCroppedRect.minY * scaleY,
            width: alphaCroppedRect.width * scaleX,
            height: alphaCroppedRect.height * scaleY
        )

        // Unlike `frameInTarget`, `alphaCroppedRect` is already top-left like `cropping(to:)`, so no flip
        guard let trimmed = image.cropping(to: scaledTrim) else {
            throw EditError(key, .failedToEncode)
        }
        return trimmed
    }

    private static func patch(
        sheet: CGImage,
        replacing frame: CGRect,
        with replacement: CGImage,
        avoiding siblingFrames: [CGRect],
        key: RenditionKey
    ) throws(EditError) -> CGImage {
        guard let context = CGContext.bitmap(width: sheet.width, height: sheet.height) else {
            throw EditError(key, .failedToEncode)
        }

        context.draw(sheet, in: CGRect(x: 0, y: 0, width: sheet.width, height: sheet.height))
        context.clear(frame)
        context.draw(replacement, in: frame)
        replicateEdges(around: frame, in: context, avoiding: siblingFrames)

        guard let patched = context.makeImage() else {
            throw EditError(key, .failedToEncode)
        }
        return patched
    }

    private static func replicateEdges(
        around frame: CGRect,
        in context: CGContext,
        avoiding siblingFrames: [CGRect]
    ) {
        // Exact copies only: redrawing `replacement` offset would resample or antialias its clip
        guard let data = context.data, context.bitsPerPixel == 32 else { return }

        let minX = Int(frame.minX.rounded()), maxX = Int(frame.maxX.rounded()) - 1
        let minY = Int(frame.minY.rounded()), maxY = Int(frame.maxY.rounded()) - 1
        guard minX <= maxX, minY <= maxY else { return }

        let pixels = data.assumingMemoryBound(to: UInt32.self)
        let rowStride = context.bytesPerRow / 4
        let sheet = CGRect(x: 0, y: 0, width: context.width, height: context.height)
        let claimed = siblingFrames.map { $0.insetBy(dx: -1, dy: -1) }

        // The buffer's rows run top-down, `frame` is bottom-left origin like the rest of CoreUI
        func pixel(_ x: Int, _ y: Int) -> Int { (context.height - 1 - y) * rowStride + x }
        func nearestInsideSlot(_ x: Int, _ y: Int) -> Int {
            pixel(min(max(x, minX), maxX), min(max(y, minY), maxY))
        }

        let margin = ((minX - 1) ... (maxX + 1)).flatMap { [($0, minY - 1), ($0, maxY + 1)] }
            + (minY ... maxY).flatMap { [(minX - 1, $0), (maxX + 1, $0)] }

        for (x, y) in margin {
            let cell = CGPoint(x: CGFloat(x) + 0.5, y: CGFloat(y) + 0.5)
            guard sheet.contains(cell), !claimed.contains(where: { $0.contains(cell) }) else { continue }
            pixels[pixel(x, y)] = pixels[nearestInsideSlot(x, y)]
        }
    }

}


// MARK: - Export

extension PackedImageCodec: RenditionCodecExport {

    static func isExportable(_ content: RenditionContent) -> Bool {
        content.rasterImage != nil
    }

    static func exportFileExtension(_ content: RenditionContent) -> String? {
        content.rasterImage == nil ? nil : "png"
    }

    static func exportData(_ content: RenditionContent) throws(RenditionContent.ExportError) -> Data {
        guard let image = content.rasterImage else { throw .unsupported }

        return try image.pngData()
    }

}


// MARK: - Payload

extension PackedImageCodec: RenditionCodecPayload {

    static func payloadFingerprint(_ content: RenditionContent) -> Data? {
        content.rasterImage?.dataProvider?.data as Data?
    }

}
