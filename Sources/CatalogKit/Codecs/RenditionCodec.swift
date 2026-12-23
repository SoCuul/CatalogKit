import CCoreUI
import CoreGraphics
import Foundation

protocol RenditionCodec {

    static var kinds: [Rendition.Kind] { get }

    static var requiresThemeStore: Bool { get }

    static var supportsEncoding: Bool { get }

    static func decode(_ context: DecodeContext) -> RenditionContent?

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult

}


// MARK: - Defaults

extension RenditionCodec {

    static var requiresThemeStore: Bool { false }

    static var supportsEncoding: Bool { true }

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        throw EditError(context.key, .unsupportedContent)
    }

}


// MARK: - Capabilities

protocol RenditionCodecPayload: RenditionCodec {

    static func payloadFingerprint(_ content: RenditionContent) -> Data?

}


protocol RenditionCodecExport: RenditionCodec {

    static func isExportable(_ content: RenditionContent) -> Bool

    static func exportFileExtension(_ content: RenditionContent) -> String?

    static func exportData(_ content: RenditionContent) throws(RenditionContent.ExportError) -> Data

}
