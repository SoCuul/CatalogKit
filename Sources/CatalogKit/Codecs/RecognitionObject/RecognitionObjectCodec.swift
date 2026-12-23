import CCoreUI
import Foundation

enum RecognitionObjectCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.recognitionObject]


    // MARK: - Decode

    // CoreUI trims the version word off before handing the bytes over, so its own reading is the only one
    static func decode(_ context: DecodeContext) -> RenditionContent? {
        guard let data = context.raw.data() as? Data else { return nil }

        return .recognitionObject(RenditionRecognitionObject(
            data: data,
            version: Int32(context.raw.objectVersion())
        ))
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .recognitionObject(let object) = context.content else {
            throw EditError(context.key, .unsupportedContent)
        }

        let generator = RawDataCodec.generator(
            for: object.data,
            context: context,
            layout: Int16(CSILayout.recognitionObject.rawValue)
        )

        // Both default to zero on the generator, which still reads back as a valid object.
        // A distilled record stores no transformation, and left at zero none is written back.
        generator.objectVersion = object.version
        if let transformation = context.rendition.attributes.recognitionObjectTransformation {
            generator.transformation = transformation.matrix
        }

        return try context.encoded(generator)
    }

}


// MARK: - Export

extension RecognitionObjectCodec: RenditionCodecExport {

    static func isExportable(_ content: RenditionContent) -> Bool {
        if case .recognitionObject = content { return true }
        return false
    }

    static func exportFileExtension(_ content: RenditionContent) -> String? {
        isExportable(content) ? "arobject" : nil
    }

    static func exportData(_ content: RenditionContent) throws(RenditionContent.ExportError) -> Data {
        guard case .recognitionObject(let object) = content else {
            throw RenditionContent.ExportError.unsupported
        }
        return object.data
    }

}


// MARK: - Payload

extension RecognitionObjectCodec: RenditionCodecPayload {

    static func payloadFingerprint(_ content: RenditionContent) -> Data? {
        guard case .recognitionObject(let object) = content else { return nil }

        var fingerprint = object.data
        withUnsafeBytes(of: object.version) { fingerprint.append(contentsOf: $0) }

        return fingerprint
    }

}
