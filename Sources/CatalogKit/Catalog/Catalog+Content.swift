import CCoreUI
import CoreGraphics
import Foundation

extension Catalog {

    /// Decodes what the rendition under `key` holds.
    ///
    /// Nothing is cached, so each call decodes the record again.
    ///
    /// - Returns: The content, or ``RenditionContent/unsupported(reason:)`` for a record no codec reads.
    ///
    /// - Throws: ``CatalogError/noRendition(_:)`` when the catalog has no record under `key`.
    public func content(of key: RenditionKey) throws(CatalogError) -> RenditionContent {
        guard let rendition = renditions[key],
              let bytes = storedRecord(of: key),
              let content = content(of: rendition, reading: bytes)
                else { throw .noRendition(key) }

        return content
    }

    func content(of rendition: Rendition, reading bytes: Data) -> RenditionContent? {
        let key = rendition.key
        let byteOrder = RenditionTable.byteOrder(ofRecord: bytes)
        guard let stored = try? CSIRecord(bytes: bytes, byteOrder: byteOrder) else { return nil }
        guard let record = stored.isProKit ? stored.translatedFromProKit(byteOrder: byteOrder) : stored else {
            return .unsupported(reason: "A ProKit record this can't translate for CoreUI")
        }

        let needsStore = !stored.isProKit && RenditionCodecRegistry.codec(for: rendition.kind)?.requiresThemeStore ?? false
        let readable = stored.isProKit ? record.bytes() : bytes
        guard let raw = needsStore ? coreUIRendition(of: key) : coreUIRendition(reading: readable, key: key) else {
            return GradientCodec.emptyGradient(in: record)
                ?? .unsupported(reason: "CoreUI doesn't read layout \(record.header.layout)")
        }

        return RenditionContent(DecodeContext(
            raw: raw,
            record: record,
            rendition: rendition,
            format: keyFormat,
            catalog: self
        ))
    }

    /// Looks up the color named `name`, as it is defined for `appearance`.
    ///
    /// - Parameters:
    ///   - name: The color's name, as an asset or its own record has it.
    ///   - appearance: A key's ``RenditionKey/Attribute/appearance`` value.
    ///     A color with no variant for it answers with the first one it has.
    ///
    /// - Returns: Nil when the catalog has no color named `name`.
    public func color(named name: String, appearance: UInt16 = 0) -> CGColor? {
        let candidates = renditions(named: name).filter { $0.kind == .color }
        guard let match = candidates.first(where: { $0.key[.appearance] == appearance }) ?? candidates.first,
              case .color(let color) = try? content(of: match.key)
                else { return nil }

        return color.cgColor
    }

    /// Crops the packed member under `key` from its sheet and restores its authored canvas, which the sheet trims.
    ///
    /// - Returns: Nil when `key` isn't a member, or its sheet holds no pixels.
    public func image(ofPackedMember key: RenditionKey) -> CGImage? {
        guard let record = record(of: key),
              let target = record.linkedKey,
              let frame = record.linkedFrame,
              case .image(let sheet) = try? content(of: keyFormat.key(target))
                else { return nil }

        // The frame counts up from the sheet's bottom edge, cropping from its top
        let cropped = sheet.cropping(to: CGRect(
            x: frame.minX,
            y: CGFloat(sheet.height) - frame.maxY,
            width: frame.width,
            height: frame.height
        ))

        guard let cropped,
              let (canvas, trim) = record.alphaCroppedFrame,
              canvas != trim.size,
              let context = CGContext.bitmap(size: canvas)
                else { return cropped }

        // The trim counts down from the canvas's top edge
        context.draw(cropped, in: CGRect(
            x: trim.minX,
            y: canvas.height - trim.maxY,
            width: trim.width,
            height: trim.height
        ))
        return context.makeImage()
    }

}


// MARK: - Records

extension Catalog {

    /// Reads the record under `key` exactly as the catalog stores it, edits included.
    public func storedRecord(of key: RenditionKey) -> Data? {
        if let workingCopy { return workingCopy.record(forKey: keyFormat.stored(key)) }
        guard let reader else { return nil }

        let stored = keyFormat.stored(key).bytes(byteOrder: reader.byteOrder)
        return reader.store.value(forKey: stored, inTree: "RENDITIONS")
    }

    func record(of key: RenditionKey) -> CSIRecord? {
        guard let bytes = storedRecord(of: key) else { return nil }

        return try? CSIRecord(bytes: bytes, byteOrder: RenditionTable.byteOrder(ofRecord: bytes))
    }

    func coreUIRendition(of key: RenditionKey) -> CUIThemeRendition? {
        coreUI?.themeStore.rendition(forKey: keyFormat.tokens(key))
    }

    func coreUIRendition(reading record: Data, key: RenditionKey) -> CUIThemeRendition? {
        CUIThemeRendition.reading(record, key: keyFormat.tokens(key), distilledVersion: header.frameworkVersion)
    }

}
