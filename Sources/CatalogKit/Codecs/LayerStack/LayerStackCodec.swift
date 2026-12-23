import CCoreUI
import CoreGraphics
import Foundation

enum LayerStackCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.layerStack]


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        let references = (context.raw.layerReferences() as? [CUIRenditionLayerReference]) ?? []
        let header = context.record.header
        let isGroup = NSStringFromClass(type(of: context.raw)) == "_CUILayerGroupRendition"
        let kind = RenditionLayerStack.Kind(layout: CSILayout(rawValue: header.layout), isGroup: isGroup)

        return .layerStack(RenditionLayerStack(
            layers: references.map { RenditionLayerReference($0, format: context.format) },
            kind: kind,
            size: kind == .iconGroup ? iconCanvas(ofGroup: context.rendition, in: context.catalog) : canvas(header)
        ))
    }

    private static func canvas(_ header: CSIHeader) -> CGSize {
        CGSize(width: Int(header.width), height: Int(header.height))
    }

    // A group has no canvas of its own, so it takes the canvas of the icon it belongs to
    private static func iconCanvas(ofGroup group: Rendition, in catalog: Catalog) -> CGSize {
        var best: Rendition?
        for candidate in catalog.referrers(of: group.key) where candidate.payloadInfo.layout == .iconLayerStack {
            if best == nil || candidate.key.proximity(to: group.key) > best!.key.proximity(to: group.key) {
                best = candidate
            }
        }

        return best.map { CGSize(width: $0.payloadInfo.pixelWidth, height: $0.payloadInfo.pixelHeight) } ?? .zero
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .layerStack(let stack) = context.content else {
            throw EditError(context.key, .unsupportedContent)
        }

        // An icon group's canvas belongs to its icon, so an untouched one keeps the record's
        var canvas = stack.size
        if case .layerStack(let original) = context.original, original.size == stack.size {
            canvas = Self.canvas(context.record.header)
        }

        let generator = CSIGenerator(layerStackData: Data(), withCanvasSize: canvas)
        for layer in stack.layers {
            guard let reference = layer.cuiReference(format: context.format) else {
                throw EditError(context.key, .requiresNewerMacOS)
            }

            generator.addLayerReference(reference)
        }

        // Only the layout tells the stack kinds apart, and the generator only writes a plain one
        let layout = context.record.header.layout
        return try context.encoded(generator) { record in
            record.header.layout = layout
        }
    }

}
