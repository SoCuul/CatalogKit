import CCoreUI
import CoreGraphics
import Foundation

enum ExternalLinkCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.externalLink]

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        // Sorted, since a set's own order changes from one read to the next
        let tags = (context.raw.externalTags() as? Set<String>)?.sorted() ?? []
        return .externalLink(
            assetPackIdentifier: context.raw.assetPackIdentifier() as? String,
            tags: tags
        )
    }

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .externalLink(let identifier, let tags) = context.content,
              let identifier
                else { throw EditError(context.key, .unsupportedContent) }

        let generator = CSIGenerator(externalReference: identifier, tags: Set(tags))

        return try context.encoded(generator)
    }

}
