import CCoreUI
import CoreGraphics
import Foundation

enum NameContentCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.nameContent, .recognitionGroup]

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        .nameContent(names: (context.raw.contentNames() as? [String]) ?? [])
    }

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .nameContent(let names) = context.content else {
            throw EditError(context.key, .unsupportedContent)
        }

        return try context.encoded(CSIGenerator(nameList: names))
    }

}
