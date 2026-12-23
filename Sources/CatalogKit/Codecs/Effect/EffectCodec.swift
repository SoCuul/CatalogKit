import CCoreUI
import CoreGraphics
import Foundation

enum EffectCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.effect]


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        guard let preset = context.raw.effectPreset() else { return nil }
        return .effect(preset.decodedEffects)
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .effect(let effects) = context.content,
              let original = context.raw.effectPreset()
                else { throw EditError(context.key, .unsupportedContent) }

        let preset: CUIShapeEffectPreset
        if case .effect(effects) = context.original {
            preset = original
        }
        else {
            guard original.isFullyModeled else {
                throw EditError(context.key, .partiallyModeledContent)
            }
            guard let rebuilt = effects.shapeEffectPreset(effectScale: original.effectScale()) else {
                throw EditError(context.key, .failedToEncode)
            }
            preset = rebuilt
        }

        let generator = CSIGenerator(
            shapeEffectPreset: preset,
            forScaleFactor: UInt32(context.raw.scale())
        )

        return try context.encoded(generator)
    }

}


// MARK: - Preview

extension EffectCodec: RenditionCodecPreview {

    private static let sampleText = "Ag"

    private static let thumbnailSide: CGFloat = 128

    static func preview(_ context: PreviewContext) -> CGImage? {
        guard case .effect(let effects) = context.content else { return nil }

        switch context.size {
            case .natural(let scale):
                let side = thumbnailSide * scale
                return previewImage(effects, raw: context.raw,
                                    size: CGSize(width: side, height: side), scale: 2)

            case .pixels(let pixelSize):
                return previewImage(effects, raw: context.raw, size: pixelSize, scale: 1)

            case .points(let pointSize, let scale):
                return previewImage(effects, raw: context.raw, size: pointSize, scale: scale)
        }
    }

    private static func previewImage(
        _ effects: [RenditionEffect],
        raw: CUIThemeRendition?,
        size: CGSize,
        scale: CGFloat
    ) -> CGImage? {
        guard let base = raw?.effectPreset() else { return nil }
        return effects.cgImage(
            text: sampleText,
            pointSize: size,
            scale: scale,
            effectScale: base.effectScale(),
            base: base
        )
    }

}
