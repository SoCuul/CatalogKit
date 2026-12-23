import CCoreUI
import CoreGraphics

struct CompositeBaker {

    let catalog: Catalog

    // Parallax Previewer's `layerutil` places a radiosity glow differently from Xcode
    private var isLayerutil: Bool { catalog.header.mainVersion.contains("PROGRAM:layerutil") }


    // MARK: - Baking

    func image(for baked: Rendition, of stack: RenditionKey) -> CGImage? {
        guard let content = catalog.layerStack(at: stack)?.content else { return nil }

        let image = content.isLayeredIcon
            ? iconImage(for: baked, of: stack)
            : plainImage(for: baked, of: content, at: stack)

        // A build tool stores art that covers its whole canvas as opaque
        return image?.withoutUnusedAlpha
    }

    // Drawn from the layer art at the baked image's own scale and idiom
    private func plainImage(for baked: Rendition, of stack: RenditionLayerStack, at stackKey: RenditionKey) -> CGImage? {
        let renderer = LayerStackRenderer(catalog: catalog)
        guard let composite = renderer.composite(of: stack, near: baked.key, inside: [stackKey]) else {
            return nil
        }
        guard baked.key.part == .radiosityImage else { return composite }

        return radiosity(of: composite, scale: Int64(baked.key[.scale]))
    }

    // Xcode's glow sits raised and clipped, where `layerutil` centers it
    private func radiosity(of composite: CGImage, scale: Int64) -> CGImage? {
        guard !isLayerutil else {
            return CUINamedLayerStack.createRadiosityImage(with: composite, displayScale: scale)
        }
        guard let context = CGContext.bitmap(width: composite.width, height: composite.height) else { return nil }

        let lift = Catalog.radiosityMargin * CGFloat(scale)
        let size = CGSize(width: composite.width, height: composite.height)
        context.draw(composite, in: CGRect(origin: CGPoint(x: 0, y: lift), size: size))

        return context.makeImage().flatMap { CUINamedLayerStack.createRadiosityImage(with: $0, displayScale: scale) }
    }

    // What a build tool bakes for systems without IconRendering: flat 26 glass, inset only on the Mac, and tinted drawn white on dark
    private func iconImage(for baked: Rendition, of stack: RenditionKey) -> CGImage? {
        let appearance = LayeredIconAppearance(catalog.appearance(of: baked.key))
        guard appearance == catalog.iconAppearance(of: stack), baked.payloadInfo.pixelWidth > 0 else { return nil }

        let idiom = baked.key.idiom
        let scale = max(Int(baked.key[.scale]), 1)
        var options = IconRenderer.Options(
            idiom: idiom,
            scale: scale,
            designGeneration: .generation26,
            usesLegacyInsetting: idiom == .universal || idiom == .mac ? nil : false,
            style: .legacy(idiom: idiom, maskToIconShape: false)
        )
        if appearance == .tinted {
            options.appearance = .dark
            options.mode = .tinted(CGColor(gray: 1, alpha: 1))
        }

        return IconRenderer.image(
            for: stack,
            in: catalog,
            pixelSize: baked.payloadInfo.pixelWidth / scale,
            options: options
        )
    }

}
