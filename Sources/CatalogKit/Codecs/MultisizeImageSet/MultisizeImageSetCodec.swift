import CCoreUI
import CoreGraphics
import Foundation

enum MultisizeImageSetCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.multisizeImageSet]


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        let entries = (context.raw.sizeIndexes() as? [NSObject])?.map { entry in
            MultisizeImageSetEntry(
                size: (entry.value(forKey: "size") as? NSValue)?.sizeValue ?? .zero,
                index: (entry.value(forKey: "index") as? NSNumber)?.intValue ?? 0,
                rawIdiom: (entry.value(forKey: "idiom") as? NSNumber)?.intValue ?? 0,
                subtype: (entry.value(forKey: "subtype") as? NSNumber)?.intValue ?? 0
            )
        } ?? []
        return .multisizeImageSet(entries: entries)
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        // An entry's idiom and subtype are read from the key, not the record, so only the key's fit
        let idiom = Int(context.key[.idiom])
        let subtype = Int(context.key[.subtype])
        guard case .multisizeImageSet(let entries) = context.content,
              entries.allSatisfy({ [0, idiom].contains($0.rawIdiom) && [0, subtype].contains($0.subtype) })
                else { throw EditError(context.key, .unsupportedContent) }

        var sizesByIndex: [NSNumber: NSValue] = [:]
        for entry in entries {
            sizesByIndex[NSNumber(value: entry.index)] = NSValue(size: entry.size)
        }
        let generator = CSIGenerator(
            multisizeImageSetNamed: context.rendition.name,
            sizesByIndex: sizesByIndex
        )

        return try context.encoded(generator)
    }

}
