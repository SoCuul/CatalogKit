import CCoreUI
import Foundation

enum TextStyleCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.textStyle]


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        let found = context.catalog.coreUI?.catalog.textStyle(
            withName: context.name,
            displayGamut: Int64(context.key[.displayGamut]),
            appearanceName: nil
        )
        guard let style = found as? CUITextStyle else { return .textStyle(RenditionTextStyle()) }

        return .textStyle(RenditionTextStyle(
            fontName: style.fontName,
            fontSize: style.fontSize,
            maxPointSize: style.maxPointSize,
            minPointSize: style.minPointSize,
            scalingStyle: style.scalingStyle,
            alignment: style.alignment
        ))
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .textStyle(let style) = context.content, let fontName = style.fontName else {
            throw EditError(context.key, .unsupportedContent)
        }

        let generator = CSIGenerator(
            textStyleNamed: context.rendition.name,
            fontName: fontName,
            fontSize: style.fontSize,
            maxPointSize: style.maxPointSize,
            minPointSize: style.minPointSize,
            scalingStyle: Int16(truncatingIfNeeded: style.scalingStyle),
            alignment: Int16(truncatingIfNeeded: style.alignment)
        )

        return try context.encoded(generator)
    }

}
