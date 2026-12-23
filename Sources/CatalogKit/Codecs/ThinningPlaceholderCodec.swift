import CCoreUI
import CoreGraphics
import Foundation

enum ThinningPlaceholderCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.thinningPlaceholder]

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        .thinningPlaceholder
    }

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .thinningPlaceholder = context.content else {
            throw EditError(context.key, .unsupportedContent)
        }

        // The placeholder class reports a pixel format of 0, which the raw-data initializer raises on
        let generator = CSIGenerator(
            rawData: Data(),
            pixelFormat: Rendition.PayloadInfo.PixelFormat.data.rawValue,
            layout: Int16(CSILayout.thinningPlaceholder.rawValue)
        )

        return try context.encoded(generator)
    }

}
