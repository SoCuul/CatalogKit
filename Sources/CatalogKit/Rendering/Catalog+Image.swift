import CoreGraphics

extension Catalog {

    /// Draws the rendition under `key` at its natural size multiplied by `scale`.
    ///
    /// Content that holds pixels hands them back as they are, whatever the scale.
    ///
    /// - Returns: Nil for content with no single image to show.
    public func image(of key: RenditionKey, scale: CGFloat = 1) -> CGImage? {
        guard let content = try? content(of: key) else { return nil }

        return image(of: content, at: key, scale: scale)
    }

    /// Draws the rendition under `key` at exactly `pixelSize`.
    ///
    /// Vector, gradient and effect content redraws at that size, and everything else is resampled.
    ///
    /// - Returns: Nil for content with no single image to show.
    public func image(of key: RenditionKey, pixelSize: CGSize) -> CGImage? {
        guard let content = try? content(of: key) else { return nil }

        return preview(content, at: key, size: .pixels(pixelSize))
            ?? image(of: content, at: key, scale: 1)?.resampled(to: pixelSize)
    }

    /// Draws the rendition under `key` at `pointSize`, for a display whose backing scale factor is `scale`.
    ///
    /// Only an effect tells this from ``image(of:pixelSize:)``:
    /// its sample glyph lays out in points, so the pixel form would draw larger text, not sharper.
    ///
    /// - Returns: Nil for content with no single image to show.
    public func image(of key: RenditionKey, pointSize: CGSize, scale: CGFloat) -> CGImage? {
        guard let content = try? content(of: key) else { return nil }

        return image(of: content, at: key, pointSize: pointSize, scale: scale)
    }

    /// Draws `content` as if it were the rendition under `key`.
    ///
    /// Use it to show an edit that hasn't been committed.
    ///
    /// - Returns: Nil for content with no single image to show.
    public func image(
        of content: RenditionContent,
        at key: RenditionKey,
        pointSize: CGSize,
        scale: CGFloat
    ) -> CGImage? {
        let pixelSize = CGSize(width: pointSize.width * scale, height: pointSize.height * scale)
        return preview(content, at: key, size: .points(pointSize, scale: scale))
            ?? preview(content, at: key, size: .pixels(pixelSize))
            ?? image(of: content, at: key, scale: 1)?.resampled(to: pixelSize)
    }

    /// Measures the size the rendition under `key` draws at.
    ///
    /// - Returns: Nil for content with no single image to show.
    public func naturalSize(of key: RenditionKey) -> CGSize? {
        guard let content = try? content(of: key) else { return nil }

        if let raster = content.rasterImage {
            return CGSize(width: raster.width, height: raster.height)
        }
        if case .layerStack(let stack) = content {
            return stack.size
        }

        return RenditionCodecRegistry.previewCodec(for: content)?.naturalSize(content, raw: coreUIRendition(of: key))
    }

    private func image(of content: RenditionContent, at key: RenditionKey, scale: CGFloat) -> CGImage? {
        if let raster = content.rasterImage { return raster }
        if case .layerStack = content { return compositeImage(of: key) }

        return preview(content, at: key, size: .natural(scale: scale))
    }

    private func preview(_ content: RenditionContent, at key: RenditionKey, size: PreviewContext.Size) -> CGImage? {
        guard let codec = RenditionCodecRegistry.previewCodec(for: content) else { return nil }

        return codec.preview(PreviewContext(
            content: content,
            raw: coreUIRendition(of: key),
            size: size,
            color: { [self] name in color(named: name, appearance: key[.appearance]) }
        ))
    }

}


// MARK: - Symbols

extension Catalog {

    /// Finds the images `document`'s multicolor layers are filled with, as this catalog files them.
    ///
    /// - Returns: The sharpest image drawn for any appearance, under each of ``SVGDocument/symbolFillImageNames`` the catalog holds.
    public func symbolFillImages(for document: SVGDocument) -> [String: CGImage] {
        var images: [String: CGImage] = [:]
        for name in document.symbolFillImageNames {
            let best = renditions(named: name).min { rendition, other in
                (rendition.key[.appearance], other.key[.scale]) < (other.key[.appearance], rendition.key[.scale])
            }
            images[name] = best.flatMap { (try? content(of: $0.key))?.rasterImage }
        }

        return images
    }

}
