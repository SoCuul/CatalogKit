import CoreGraphics

struct LayerStackRenderer {

    let catalog: Catalog


    // MARK: - Drawing

    func composite(
        of stack: RenditionLayerStack,
        near stackKey: RenditionKey,
        inside ancestors: Set<RenditionKey>
    ) -> CGImage? {
        var drawable: [(layer: RenditionLayerReference, image: CGImage)] = []
        for layer in stack.layers {
            guard let reference = layer.referenceKey,
                  let content = catalog.layerContent(for: reference, near: stackKey),
                  !ancestors.contains(content.key),
                  let image = image(of: content, near: stackKey, inside: ancestors)
                    else { continue }

            let fill = layer.fillName.flatMap(catalog.fill(named:))
            drawable.append((layer, fill.flatMap { filled(image, with: $0) } ?? image))
        }

        let canvas = stack.size
        guard canvas.width > 0, canvas.height > 0 else { return nil }

        // A stack hidden for this appearance would draw empty, so show what it holds, as the icon render does
        let isHidden = drawable.allSatisfy { $0.layer.opacity == 0 }

        // Drawn at the artwork's own resolution, so a 2x layer in a 1x stack isn't downsampled
        let widest = drawable.map { CGFloat($0.image.width) }.max() ?? canvas.width
        let scale = min(4, max(1, (widest / canvas.width).rounded()))

        guard let context = CGContext.bitmap(width: Int(canvas.width * scale), height: Int(canvas.height * scale)) else {
            return nil
        }

        context.scaleBy(x: scale, y: scale)
        for (layer, image) in drawable {
            // Frames count from the top-left, and a layer with no frame of its own fills the stack
            let frame = layer.frame.isEmpty
                ? CGRect(origin: .zero, size: canvas)
                : CGRect(
                    x: layer.frame.minX,
                    y: canvas.height - layer.frame.maxY,
                    width: layer.frame.width,
                    height: layer.frame.height
                )

            context.setAlpha(isHidden ? 1 : layer.opacity)
            context.setBlendMode(CGBlendMode(rawValue: Int32(layer.rawBlendMode)) ?? .normal)
            context.draw(image, in: frame)
        }

        return context.makeImage()
    }

    // A nested group's content is a stack rather than pixels, so it draws through here too
    private func image(of content: Rendition, near stackKey: RenditionKey, inside ancestors: Set<RenditionKey>) -> CGImage? {
        guard let nested = catalog.layerStack(at: content.key)?.content else {
            return catalog.image(of: content.key)
        }

        if let baked = catalog.flattenedImage(of: content.key), let image = catalog.image(of: baked.key) {
            return image
        }

        return composite(of: nested, near: stackKey, inside: ancestors.union([content.key]))
    }

    // An icon layer's artwork is the silhouette. The fill is what changes between a group's appearances.
    private func filled(_ image: CGImage, with fill: Rendition) -> CGImage? {
        let bounds = CGRect(x: 0, y: 0, width: image.width, height: image.height)
        guard let content = try? catalog.content(of: fill.key),
              paints(content, at: fill.key),
              let context = CGContext.bitmap(size: bounds.size)
                else { return nil }

        if case .color(let color) = content {
            context.setFillColor(color.cgColor)
            context.fill(bounds)
        }
        else if let ramp = catalog.image(of: fill.key, pixelSize: bounds.size) {
            context.draw(ramp, in: bounds)
        }
        else {
            return nil
        }

        context.setBlendMode(.destinationIn)
        context.draw(image, in: bounds)
        return context.makeImage()
    }

    // A clear fill is glass, which only shows as refraction this doesn't draw.
    // Painting it would erase the shape, so the artwork's own colors stand in.
    private func paints(_ fill: RenditionContent, at key: RenditionKey) -> Bool {
        if case .color(let color) = fill { return color.cgColor.alpha > 0 }

        let gradient = fill.gradient { [catalog] name in
            catalog.color(named: name, appearance: key[.appearance])
        }
        guard let gradient else { return true }

        return gradient.resolvedColorStops.contains { $0.color.alpha > 0 }
    }

}
