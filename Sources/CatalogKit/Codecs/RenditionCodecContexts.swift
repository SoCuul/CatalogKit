import CCoreUI
import CoreGraphics
import Foundation

struct DecodeContext {

    let raw: CUIThemeRendition

    let record: CSIRecord

    let rendition: Rendition

    let format: RenditionKey.Format

    let catalog: Catalog

    var key: RenditionKey { rendition.key }
    var name: String { rendition.name }

}


struct EncodeContext {

    let rendition: Rendition

    let content: RenditionContent

    let original: RenditionContent

    let raw: CUIThemeRendition

    let record: CSIRecord

    let format: RenditionKey.Format

    let catalog: Catalog

    var key: RenditionKey { rendition.key }

    func encoded(
        _ generator: CSIGenerator,
        amending amend: (inout CSIRecord) -> Void = { _ in }
    ) throws(EditError) -> EncodeResult {
        generator.applyCommon(rendition: rendition, stored: record)

        guard let record = generator.record(preserving: record, attributes: rendition.attributes, amending: amend) else {
            throw EditError(key, .failedToEncode)
        }

        return EncodeResult(record: record, key: key)
    }

}


// MARK: - Results

struct EncodeResult {

    struct Write {
        let key: RenditionKey
        let record: CSIRecord
    }

    var writes: [Write]

    var invalidates: [RenditionKey]

    init(writes: [Write], invalidates: [RenditionKey] = []) {
        self.writes = writes
        self.invalidates = invalidates
    }

    init(record: CSIRecord, key: RenditionKey) {
        self.init(writes: [Write(key: key, record: record)])
    }

}
