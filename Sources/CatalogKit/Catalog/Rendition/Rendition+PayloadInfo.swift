extension Rendition {

    /// What a rendition's stored payload is: its size, pixel format and compression.
    ///
    /// Read-only: the encoder sets these when it writes the payload, whatever a caller asked for.
    public struct PayloadInfo: Hashable, Sendable {

        /// The header's layout field: a bitmap's slicing mode, or the class of record this is.
        ///
        /// Nil for a value ``CSILayout`` doesn't name.
        public internal(set) var layout: CSILayout?

        /// The width the header declares, in pixels.
        public internal(set) var pixelWidth = 0

        /// The height the header declares, in pixels.
        public internal(set) var pixelHeight = 0

        /// The scale the header declares, zero for a record that names none.
        public internal(set) var scale: Double = 0

        /// The CSI pixel format as a FourCC: `ARGB`, `GA8 `, `PDF `.
        ///
        /// For the named format, see ``namedPixelFormat``.
        public internal(set) var pixelFormat: UInt32 = 0

        /// How the payload is compressed inside the record.
        ///
        /// Nil for a payload that records none, such as a color.
        public internal(set) var compression: CSICompression?

        /// Whether the payload is backed by vector data rather than pixels.
        public internal(set) var isVectorBased = false

        /// Whether a texture packs six cube faces per mip level, as a `.cubetextureset` does.
        public internal(set) var isCubeMap = false

        /// The stored number of the color space the pixels are in.
        ///
        /// For the named color space, see ``colorSpace``.
        public internal(set) var colorSpaceID: UInt32 = 0

        /// The EXIF orientation the stored pixels are drawn with.
        ///
        /// They decode unrotated, so this is which way up they were written.
        public internal(set) var orientation: Orientation = .notApplicable

        /// The pixel format as a readable FourCC, or the raw number when it isn't printable.
        public var pixelFormatDescription: String {
            pixelFormat.fourCC ?? "\(pixelFormat)"
        }

        /// The kind of data the payload holds, named from its FourCC.
        public var namedPixelFormat: PixelFormat { PixelFormat(rawValue: pixelFormat) }

        /// The payload's color space, or nil for an index with no known color space.
        public var colorSpace: ColorSpace? { ColorSpace(rawValue: colorSpaceID) }


        // MARK: - Lifecycle

        public init() {}

        init(_ record: CSIRecord) {
            let header = record.header

            layout = CSILayout(rawValue: header.layout)
            pixelWidth = Int(header.width)
            pixelHeight = Int(header.height)
            scale = Double(header.scaleFactor) / 100
            pixelFormat = header.pixelFormat
            isVectorBased = header.flags.contains(.isVectorBased)
            colorSpaceID = header.colorSpaceID

            if let block = record.pixelBlockHeader {
                compression = CSICompression(rawValue: Int64(block.compression))
            }
            else if let block = record.rawDataBlock {
                compression = block.compressed == 0 ? .uncompressed : .lzfse
            }

            isCubeMap = record.textureBlockHeader?.isCubeMap ?? false

            for chunk in record.infoList.chunks {
                guard case .orientation(let stored) = chunk else { continue }

                orientation = Orientation(rawValue: stored.orientation) ?? .notApplicable
            }
        }
    }

}


// MARK: - ColorSpace

extension Rendition.PayloadInfo {

    /// The color space the payload's components are stored in, under the names Xcode's asset catalog inspector uses.
    ///
    /// Every PDF, layer stack and blob reads as ``unspecified``.
    public enum ColorSpace: UInt32, CaseIterable, Sendable, CustomStringConvertible {
        case unspecified, sRGB, grayGamma22, displayP3
        case extendedRangeSRGB, extendedRangeLinearSRGB, extendedRangeGray

        public var description: String {
            switch self {
                case .unspecified: return "Unspecified"
                case .sRGB: return "sRGB"
                case .grayGamma22: return "Gray Gamma 2.2"
                case .displayP3: return "Display P3"
                case .extendedRangeSRGB: return "Extended Range sRGB"
                case .extendedRangeLinearSRGB: return "Extended Range Linear sRGB"
                case .extendedRangeGray: return "Extended Range Gray"
            }
        }
    }

}


// MARK: - PixelFormat

extension Rendition.PayloadInfo {

    /// What a record's payload holds: pixels in one of five layouts, or a whole file of another format.
    public enum PixelFormat: Hashable, Sendable, CustomStringConvertible {
        /// 8-bit premultiplied color, FourCC `ARGB`.
        case argb
        /// 8-bit gray and alpha, FourCC `GA8 `.
        case grayAlpha8
        /// 16-bit gray and alpha, often half-float extended gray, FourCC `GA16`.
        case grayAlpha16
        /// 16-bit color, FourCC `RGB5`, found in iOS catalogs only.
        case rgb5
        /// Wide-gamut color, often half-float extended sRGB, FourCC `RGBW`.
        case rgbw
        case jpeg
        case heif
        case pdf
        case svg
        /// Opaque data, FourCC `DATA`.
        case data
        /// An unrecognized FourCC, kept as the number the header holds.
        case unknown(UInt32)

        private static let known: [PixelFormat] = [.argb, .grayAlpha8, .grayAlpha16, .rgb5, .rgbw, .jpeg, .heif, .pdf, .svg, .data]

        /// Wraps the FourCC a header stores, keeping an unrecognized one as ``unknown(_:)``.
        public init(rawValue: UInt32) {
            self = Self.known.first { $0.rawValue == rawValue } ?? .unknown(rawValue)
        }

        /// The FourCC a header stores.
        public var rawValue: UInt32 {
            switch self {
                case .argb: return "ARGB".fourCC
                case .grayAlpha8: return "GA8 ".fourCC
                case .grayAlpha16: return "GA16".fourCC
                case .rgb5: return "RGB5".fourCC
                case .rgbw: return "RGBW".fourCC
                case .jpeg: return "JPEG".fourCC
                case .heif: return "HEIF".fourCC
                case .pdf: return "PDF ".fourCC
                case .svg: return "SVG ".fourCC
                case .data: return "DATA".fourCC
                case .unknown(let value): return value
            }
        }

        public var description: String {
            switch self {
                case .argb: return "Color"
                case .grayAlpha8: return "Grayscale"
                case .grayAlpha16: return "16-bit Grayscale"
                case .rgb5: return "16-bit Color"
                case .rgbw: return "Wide Gamut"
                case .jpeg: return "JPEG"
                case .heif: return "HEIF"
                case .pdf: return "PDF"
                case .svg: return "SVG"
                case .data: return "Data"
                case .unknown(let value): return "Unknown (\(value.fourCC ?? String(value)))"
            }
        }
    }

}


// MARK: - Orientation

extension Rendition.PayloadInfo {

    /// The standard EXIF orientation values, plus one of CoreUI's own for a rendition that carries no orientation.
    public enum Orientation: UInt32, Hashable, CaseIterable, CustomStringConvertible, Sendable {
        case notApplicable = 0
        case normal = 1

        /// Mirrored horizontally, no rotation.
        case reverse = 2
        case rotate180 = 3

        /// Mirrored vertically.
        case reverseRotate180 = 4

        /// Mirrored and rotated 90°, EXIF "transpose".
        case reverseRotate90 = 5
        case rotate90 = 6

        /// Mirrored and rotated 270°, EXIF "transverse".
        case reverseRotate270 = 7
        case rotate270 = 8

        public var description: String {
            switch self {
                case .notApplicable: return "Not Applicable"
                case .normal: return "Normal"
                case .rotate90: return "Rotate 90"
                case .rotate180: return "Rotate 180"
                case .rotate270: return "Rotate 270"
                case .reverse: return "Reverse"
                case .reverseRotate90: return "Reverse Rotate 90"
                case .reverseRotate180: return "Reverse Rotate 180"
                case .reverseRotate270: return "Reverse Rotate 270"
            }
        }
    }

}
