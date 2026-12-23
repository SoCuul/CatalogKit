import CCoreSVG
import Foundation

enum BinaryVectorGlyphEncoder {

    static let feature = "Compact binary vector glyph encoding"

    private typealias Encode = @convention(c) (CGSVGDocumentRef, Bool) -> Unmanaged<CFData>?

    // New in macOS 27 along with the format itself, so looked up rather than linked
    private static let entryPoint: Encode? = {
        guard let symbol = dlsym(
            UnsafeMutableRawPointer(bitPattern: -2),  // RTLD_DEFAULT
            "CUICreateBinaryVectorGlyphFromSVGDocument"
        ) else {
            CoreUICompatibility.shared.reportMissing(feature)
            return nil
        }

        return unsafeBitCast(symbol, to: Encode.self)
    }()

    static var isAvailable: Bool { entryPoint != nil }

    static func encode(_ document: SVGDocument) -> Data? {
        guard let entryPoint, let doc = document.doc else { return nil }

        // It returns nil unless the flag is set
        guard let data = entryPoint(doc, true)?.takeRetainedValue() as Data?, !data.isEmpty else { return nil }

        return data
    }

}
