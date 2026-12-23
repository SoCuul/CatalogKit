/// The two forms a vector glyph's payload is stored in: CoreUI's compact binary encoding, or plain SVG text.
///
/// Binary is what Apple authors symbols in, and is much smaller.
/// It can't hold an arc or a view box that doesn't start at the origin, so only ``xml`` stores every document.
public enum GlyphFormat: CaseIterable, Hashable, Sendable, CustomStringConvertible {
    case binary
    case xml

    /// Whether this macOS can write the form back.
    ///
    /// Only ``binary`` can be missing: its encoder arrived with the format in macOS 27, where ``xml`` is CoreSVG's own serializer.
    public var isWritable: Bool {
        self == .xml || BinaryVectorGlyphEncoder.isAvailable
    }

    public var description: String {
        switch self {
            case .binary: return "Binary"
            case .xml: return "XML"
        }
    }

    var layout: CSILayout {
        switch self {
            case .binary: return .binaryVectorGlyph
            case .xml: return .vectorGlyph
        }
    }
}
