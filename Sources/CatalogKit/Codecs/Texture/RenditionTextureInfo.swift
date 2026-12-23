/// Metadata for a GPU texture, carried alongside its rasterized preview.
public struct RenditionTextureInfo: Hashable, Sendable {

    /// Whether this rendition packs six cube faces per mip level rather than one 2D image.
    ///
    /// The faces aren't addressable individually.
    public var isCubeMap: Bool

    /// The texture array's length, 1 for an ordinary texture.
    public var arrayLength: Int

    /// How many mip levels the texture has.
    public var mipmapLevelCount: Int

    /// Which mip level this preview is.
    public var mipLevel: Int

    /// The stored format, in `MTLPixelFormat` numbering. See ``namedPixelFormat``.
    public var pixelFormat: UInt64

    /// The channel count, or 0 for a compressed, packed or unrecognized format.
    public var componentsPerPixel: Int

    /// The bytes per pixel, or 0 for a compressed, packed or unrecognized format.
    public var bytesPerPixel: Int

    /// Whether the format carries an alpha channel.
    public var hasAlpha: Bool

    /// Whether the components are floating point.
    public var isFloat: Bool

    /// Whether the components are integers rather than normalized values.
    public var isInteger: Bool

    /// Whether the components are sRGB-encoded rather than linear.
    public var isSRGB: Bool

    /// Whether the format is block-compressed, BC or ASTC, and so holds blocks rather than pixels.
    public var isCompressed: Bool

    /// How the color channels are interpreted, as stored. See ``interpretation``.
    public var rawInterpretation: Int64

    /// Whether the texture holds data or color, and whether that color is premultiplied, or nil for an unrecognized value.
    public var interpretation: Interpretation? { Interpretation(rawValue: rawInterpretation) }

    public init(
        isCubeMap: Bool,
        arrayLength: Int,
        mipmapLevelCount: Int,
        mipLevel: Int,
        pixelFormat: UInt64,
        componentsPerPixel: Int,
        bytesPerPixel: Int,
        hasAlpha: Bool,
        isFloat: Bool,
        isInteger: Bool,
        isSRGB: Bool,
        isCompressed: Bool,
        rawInterpretation: Int64
    ) {
        self.isCubeMap = isCubeMap
        self.arrayLength = arrayLength
        self.mipmapLevelCount = mipmapLevelCount
        self.mipLevel = mipLevel
        self.pixelFormat = pixelFormat
        self.componentsPerPixel = componentsPerPixel
        self.bytesPerPixel = bytesPerPixel
        self.hasAlpha = hasAlpha
        self.isFloat = isFloat
        self.isInteger = isInteger
        self.isSRGB = isSRGB
        self.isCompressed = isCompressed
        self.rawInterpretation = rawInterpretation
    }

    /// The stored Metal pixel format, or nil for one with no case.
    public var namedPixelFormat: PixelFormat? { PixelFormat(rawValue: pixelFormat) }

    /// The pixel format's name, e.g. "RGBA8 Unorm sRGB".
    ///
    /// A format ``PixelFormat`` doesn't name is described from its size and flags, which can't distinguish signed variants.
    public var pixelFormatDescription: String {
        if let named = namedPixelFormat { return named.description }

        guard componentsPerPixel > 0, bytesPerPixel > 0 else {
            return isCompressed ? "Compressed" + (isSRGB ? " sRGB" : "") : "Format \(pixelFormat)"
        }
        let channels = ["", "R", "RG", "RGB", "RGBA"][min(componentsPerPixel, 4)]
        let bitsPerComponent = (bytesPerPixel * 8) / componentsPerPixel
        let numericType = isFloat ? "Float" : (isInteger ? "Int" : "Unorm")
        var description = "\(channels)\(bitsPerComponent) \(numericType)"
        if isSRGB { description += " sRGB" }
        return description
    }

}


// MARK: - Interpretation

extension RenditionTextureInfo {

    /// How CoreUI interprets a texture's color channels.
    ///
    /// Xcode authors this as a texture set's content intent.
    public enum Interpretation: Int64, Hashable, Sendable, CustomStringConvertible {
        case data = 0
        case color = 1
        case colorPremultiplied = 2

        public var description: String {
            switch self {
                case .data: return "Data"
                case .color: return "Color"
                case .colorPremultiplied: return "Color (Premultiplied)"
            }
        }
    }

}
