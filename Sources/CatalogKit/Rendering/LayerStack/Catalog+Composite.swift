import CoreGraphics

extension Catalog {

    /// Draws the whole layer stack under `stack` as one image.
    ///
    /// A layered icon renders through ``IconRenderer`` where available, or shows its baked image where not.
    /// Every other stack is drawn from its layers, so it follows edits.
    ///
    /// - Parameters:
    ///   - stack: The key of a layer stack, or of a layered icon's group.
    ///   - renderPixelSize: The side of a rendered icon, while any other composite keeps its size.
    ///
    /// - Returns: Nil where nothing draws the stack.
    public func compositeImage(
        of stack: RenditionKey,
        renderPixelSize: Int = IconRenderer.defaultPixelSize
    ) -> CGImage? {
        // A group the renderer can't isolate has no image, rather than its layers drawn flat
        guard !IconRenderer.canRender(stack, in: self) else {
            return IconRenderer.image(for: stack, in: self, pixelSize: renderPixelSize)
        }
        guard let content = layerStack(at: stack)?.content else { return nil }

        let flattened = flattenedImage(of: stack)
        if !content.isLayeredIcon || flattened == nil,
           let drawn = LayerStackRenderer(catalog: self).composite(of: content, near: flattened?.key ?? stack, inside: [stack])
        {
            return drawn
        }

        return flattened.flatMap { image(of: $0.key) }
    }

    /// Checks whether the stack under `stack` has a composite image to draw.
    ///
    /// Checks without drawing, so it's much cheaper than calling ``compositeImage(of:renderPixelSize:)`` and testing for nil.
    public func hasCompositeImage(of stack: RenditionKey) -> Bool {
        if IconRenderer.canRender(stack, in: self) || flattenedImage(of: stack) != nil { return true }
        guard let content = layerStack(at: stack)?.content, !content.isLayeredIcon else { return false }

        return content.layers.contains { layer in
            let targets = targets(of: layer, in: stack)
            return targets.content != nil || targets.fill != nil
        }
    }

    /// Draws the composite as it leaves the catalog.
    ///
    /// - Returns: An image ``IconRenderer/defaultPixelSize`` square,
    ///   which a drawn or baked composite is scaled to fit and centered in rather than stretched.
    public func exportImage(of stack: RenditionKey) -> CGImage? {
        compositeImage(of: stack)?.fittedInSquare(side: IconRenderer.defaultPixelSize)
    }

    /// Finds which appearance the layered icon or icon group under `stack` is authored for.
    ///
    /// - Returns: Nil for any other rendition.
    public func iconAppearance(of stack: RenditionKey) -> LayeredIconAppearance? {
        guard let content = layerStack(at: stack)?.content, content.isLayeredIcon else { return nil }

        return LayeredIconAppearance(appearance(of: stack))
    }

}
