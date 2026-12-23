extension RenditionTextureInfo {

    /// A texture's stored pixel format, in `MTLPixelFormat` numbering, with case names following Metal's spelling.
    ///
    /// A format outside these still decodes and gets a ``RenditionTextureInfo/pixelFormatDescription``, without a name.
    public enum PixelFormat: UInt64, Hashable, Sendable, CustomStringConvertible {
        case invalid = 0
        case a8Unorm = 1
        case r8Unorm = 10
        case r8Unorm_srgb = 11
        case r8Snorm = 12
        case r16Unorm = 20
        case r16Snorm = 22
        case r16Float = 25
        case rg8Unorm = 30
        case rg8Unorm_srgb = 31
        case rg8Snorm = 32
        case r32Float = 55
        case rg16Unorm = 60
        case rg16Snorm = 62
        case rg16Float = 65
        case rgba8Unorm = 70
        case rgba8Unorm_srgb = 71
        case rgba8Snorm = 72
        case bgra8Unorm = 80
        case bgra8Unorm_srgb = 81
        case rgb10a2Unorm = 90
        case rg11b10Float = 92
        case rgb9e5Float = 93
        case bgra10_xr_srgb = 553
        case bgr10_xr_srgb = 555
        case rg32Float = 105
        case rgba16Unorm = 110
        case rgba16Snorm = 112
        case rgba16Float = 115
        case rgba32Float = 125
        case bc1_rgba = 130
        case bc1_rgba_srgb = 131
        case bc2_rgba = 132
        case bc2_rgba_srgb = 133
        case bc3_rgba = 134
        case bc3_rgba_srgb = 135
        case bc4_rUnorm = 140
        case bc4_rSnorm = 141
        case bc5_rgUnorm = 142
        case bc5_rgSnorm = 143
        case bc7_rgbaUnorm = 152
        case bc7_rgbaUnorm_srgb = 153
        case astc_4x4_srgb = 186
        case astc_8x8_srgb = 194
        case astc_4x4_ldr = 204
        case astc_8x8_ldr = 212

        public var description: String {
            switch self {
                case .invalid: return "invalid"
                case .a8Unorm: return "A8 Unorm"
                case .r8Unorm: return "R8 Unorm"
                case .r8Unorm_srgb: return "R8 Unorm sRGB"
                case .r8Snorm: return "R8 Snorm"
                case .r16Unorm: return "R16 Unorm"
                case .r16Snorm: return "R16 Snorm"
                case .r16Float: return "R16 Float"
                case .rg8Unorm: return "RG8 Unorm"
                case .rg8Unorm_srgb: return "RG8 Unorm sRGB"
                case .rg8Snorm: return "RG8 Snorm"
                case .r32Float: return "R32 Float"
                case .rg16Unorm: return "RG16 Unorm"
                case .rg16Snorm: return "RG16 Snorm"
                case .rg16Float: return "RG16 Float"
                case .rgba8Unorm: return "RGBA8 Unorm"
                case .rgba8Unorm_srgb: return "RGBA8 Unorm sRGB"
                case .rgba8Snorm: return "RGBA8 Snorm"
                case .bgra8Unorm: return "BGRA8 Unorm"
                case .bgra8Unorm_srgb: return "BGRA8 Unorm sRGB"
                case .rgb10a2Unorm: return "RGB10A2 Unorm"
                case .rg11b10Float: return "RG11B10 Float"
                case .rgb9e5Float: return "RGB9E5 Float"
                case .bgra10_xr_srgb: return "BGRA10_XR_sRGB"
                case .bgr10_xr_srgb: return "BGR10_XR_sRGB"
                case .rg32Float: return "RG32 Float"
                case .rgba16Unorm: return "RGBA16 Unorm"
                case .rgba16Snorm: return "RGBA16 Snorm"
                case .rgba16Float: return "RGBA16 Float"
                case .rgba32Float: return "RGBA32 Float"
                case .bc1_rgba: return "BC1 RGBA"
                case .bc1_rgba_srgb: return "BC1 sRGB"
                case .bc2_rgba: return "BC2 RGBA"
                case .bc2_rgba_srgb: return "BC2 sRGB"
                case .bc3_rgba: return "BC3 RGBA"
                case .bc3_rgba_srgb: return "BC3 sRGB"
                case .bc4_rUnorm: return "BC4 RUnorm"
                case .bc4_rSnorm: return "BC4 RSnorm"
                case .bc5_rgUnorm: return "BC5 RGUnorm"
                case .bc5_rgSnorm: return "BC5 RGSnorm"
                case .bc7_rgbaUnorm: return "BC7 RGBAUnorm"
                case .bc7_rgbaUnorm_srgb: return "BC7 RGBAUnorm sRGB"
                case .astc_4x4_srgb: return "ASTC 4x4 sRGB"
                case .astc_8x8_srgb: return "ASTC 8x8 sRGB"
                case .astc_4x4_ldr: return "ASTC 4x4"
                case .astc_8x8_ldr: return "ASTC 8x8"
            }
        }
    }

}
