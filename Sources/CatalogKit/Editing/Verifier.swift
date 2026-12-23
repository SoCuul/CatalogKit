import Foundation

struct Verifier {

    let catalog: Catalog

    func check(_ record: CSIRecord, stores attributes: Rendition.Attributes, at key: RenditionKey) throws(EditError) {
        guard let written = try? CSIRecord(bytes: record.bytes(), byteOrder: .little),
              written.attributes == attributes
                else { throw EditError(key, .attributesNotStored) }
    }

    func check(_ patched: CSIRecord, keepsContentOf stored: CSIRecord, for rendition: Rendition) throws(EditError) {
        guard patched.payload == stored.payload else { throw EditError(rendition.key, .lossyReencode) }

        // Properties only read back as themselves, and a theme-store kind can't decode from unsaved bytes
        var withoutProperties = patched.attributes
        withoutProperties.properties = stored.attributes.properties
        guard withoutProperties != stored.attributes,
              RenditionCodecRegistry.codec(for: rendition.kind)?.requiresThemeStore != true
                else { return }

        guard let before = catalog.content(of: rendition, reading: stored.bytes()),
              let after = catalog.content(of: rendition, reading: patched.bytes())
                else { throw EditError(rendition.key, .lossyReencode) }

        if case .unsupported = after, !before.isUnsupported {
            throw EditError(rendition.key, .lossyReencode)
        }
        if let fingerprint = before.payloadFingerprint, fingerprint != after.payloadFingerprint {
            throw EditError(rendition.key, .lossyReencode)
        }
    }

}


private extension RenditionContent {

    var isUnsupported: Bool {
        if case .unsupported = self { return true }

        return false
    }

}
