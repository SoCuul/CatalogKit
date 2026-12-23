/// How a rendition's payload is compressed inside its record.
///
/// A raw-data payload, such as a PDF or a glyph, is always ``lzfse`` or ``uncompressed``.
/// The set grows across OS releases, so an unrecognized value is carried in ``unknown(_:)`` rather than dropped.
public enum CSICompression: Hashable, Sendable, CustomStringConvertible {

    case uncompressed
    case rle
    case zip
    case lzvn
    case lzfse
    case jpegLZFSE
    case blurred
    case astc
    case paletteImage
    case hevc
    case deepmapLZFSE
    case deepmap2
    case dxtc

    /// An unrecognized codec, kept as the number the record holds.
    case unknown(Int64)

    /// Wraps the value a record stores, keeping an unrecognized one as ``unknown(_:)``.
    public init(rawValue: Int64) {
        switch rawValue {
            case 0: self = .uncompressed
            case 1: self = .rle
            case 2: self = .zip
            case 3: self = .lzvn
            case 4: self = .lzfse
            case 5: self = .jpegLZFSE
            case 6: self = .blurred
            case 7: self = .astc
            case 8: self = .paletteImage
            case 9: self = .hevc
            case 10: self = .deepmapLZFSE
            case 11: self = .deepmap2
            case 12: self = .dxtc
            default: self = .unknown(rawValue)
        }
    }

    /// The value the record stores.
    public var rawValue: Int64 {
        switch self {
            case .uncompressed: return 0
            case .rle: return 1
            case .zip: return 2
            case .lzvn: return 3
            case .lzfse: return 4
            case .jpegLZFSE: return 5
            case .blurred: return 6
            case .astc: return 7
            case .paletteImage: return 8
            case .hevc: return 9
            case .deepmapLZFSE: return 10
            case .deepmap2: return 11
            case .dxtc: return 12
            case .unknown(let value): return value
        }
    }

    public var description: String {
        switch self {
            case .uncompressed: return "Uncompressed"
            case .rle: return "RLE"
            case .zip: return "Zip"
            case .lzvn: return "LZVN"
            case .lzfse: return "LZFSE"
            case .jpegLZFSE: return "JPEG-LZFSE"
            case .blurred: return "Blurred"
            case .astc: return "ASTC"
            case .paletteImage: return "Palette Image"
            case .hevc: return "HEVC"
            case .deepmapLZFSE: return "Deepmap-LZFSE"
            case .deepmap2: return "Deepmap 2"
            case .dxtc: return "DXTC"
            case .unknown(let value): return "Unknown (\(value))"
        }
    }

}
