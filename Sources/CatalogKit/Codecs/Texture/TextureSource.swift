import CCoreUI
import CTextureIO
import CoreGraphics
import Foundation

@objc private protocol TextureContainer: NSObjectProtocol {
    func provideTextureInfo() -> TXRTextureInfo?
    @objc(provideImageInfoAtLevel:element:face:withBufferAllocator:)
    func provideImageInfo(
        atLevel level: UInt64,
        element: UInt64,
        face: UInt64,
        withBufferAllocator allocator: TXRDefaultBufferAllocator
    ) -> TXRImageInfo?
}


struct TextureSource {

    let rendition: CUIThemeRendition
    private let container: any TextureContainer
    let textureInfo: TXRTextureInfo

    var faceCount: Int { textureInfo.cubemap ? 6 : 1 }

    var elementCount: Int { max(1, Int(textureInfo.arrayLength)) }

    init?(_ rendition: CUIThemeRendition) {
        guard rendition.responds(to: NSSelectorFromString("provideTextureInfo")),
              rendition.responds(to: NSSelectorFromString("provideImageInfoAtLevel:element:face:withBufferAllocator:"))
                else { return nil }

        let container = unsafeBitCast(rendition, to: (any TextureContainer).self)
        guard let textureInfo = container.provideTextureInfo() else { return nil }

        self.rendition = rendition
        self.container = container
        self.textureInfo = textureInfo
    }

    func info(atLevel level: UInt64) -> RenditionTextureInfo {
        let format = textureInfo.pixelFormat
        let canSize = format.isSizable

        return RenditionTextureInfo(
            isCubeMap: textureInfo.cubemap,
            arrayLength: elementCount,
            mipmapLevelCount: Int(textureInfo.mipmapLevelCount),
            mipLevel: Int(level),
            pixelFormat: format,
            componentsPerPixel: canSize ? Int(TXRPixelFormatInfo.componentsPerPixel(format)) : 0,
            bytesPerPixel: canSize ? Int(TXRPixelFormatInfo.pixelBytes(format)) : 0,
            hasAlpha: TXRPixelFormatInfo.hasAlpha(format),
            isFloat: TXRPixelFormatInfo.isFloat(format),
            isInteger: TXRPixelFormatInfo.isInteger(format),
            isSRGB: TXRPixelFormatInfo.isSRGB(format),
            isCompressed: TXRPixelFormatInfo.isCompressed(format),
            rawInterpretation: rendition.textureIntepretation()
        )
    }

    func image(atLevel level: UInt64) -> CGImage? {
        // A format whose bytes don't lay out as plain components is transcoded whole, once
        let transcoded = PixelLayout(format: textureInfo.pixelFormat) == nil ? reformattedTexture() : nil

        let rows = (0 ..< elementCount).map { element in
            (0 ..< faceCount).compactMap { face in
                image(atLevel: level, element: UInt64(element), face: UInt64(face), transcoded: transcoded)
            }
        }
        let images = rows.flatMap { $0 }
        guard images.count > 1 else { return images.first }

        let width = rows.map { row in row.reduce(0) { $0 + $1.width } }.max() ?? 0
        let height = rows.map { row in row.map(\.height).max() ?? 0 }.reduce(0, +)
        guard let context = CGContext.bitmap(width: width, height: height) else { return images.first }

        // CGContext's origin is bottom-left, so lay the first element out along the top edge
        var y = height
        for row in rows {
            let rowHeight = row.map(\.height).max() ?? 0
            y -= rowHeight
            var x = 0
            for image in row {
                context.draw(image, in: CGRect(x: x, y: y, width: image.width, height: image.height))
                x += image.width
            }
        }
        return context.makeImage()
    }

    private func image(atLevel level: UInt64, element: UInt64, face: UInt64, transcoded: TXRTexture?) -> CGImage? {
        guard let layout = PixelLayout(format: textureInfo.pixelFormat) else {
            return transcoded.flatMap { image(in: $0, atLevel: level, element: element, face: face) }
        }

        let allocator = TXRDefaultBufferAllocator()
        let provided = container.provideImageInfo(
            atLevel: level,
            element: element,
            face: face,
            withBufferAllocator: allocator
        )
        guard let imageInfo = provided,
              imageInfo.error == nil,
              let buffer = imageInfo.buffer,
              let map = buffer.map(),
              let bytes = map.bytes
                else { return nil }

        return layout.image(
            base: bytes.advanced(by: Int(imageInfo.offset)),
            bytesPerRow: Int(imageInfo.bytesPerRow),
            bytesPerImage: Int(imageInfo.bytesPerImage)
        )
    }

    private func image(in converted: TXRTexture, atLevel level: UInt64, element: UInt64, face: UInt64) -> CGImage? {
        // mipmapLevels -> elements -> faces, as the uncompressed path gets them from the provider
        guard let levels = converted.mipmapLevels, Int(level) < levels.count,
              let elements = levels[Int(level)].elements, Int(element) < elements.count,
              let faces = elements[Int(element)].faces, Int(face) < faces.count
                else { return nil }

        let image = faces[Int(face)]
        guard image.error == nil,
              let map = image.buffer?.map(),
              let bytes = map.bytes,
              let layout = PixelLayout(format: converted.pixelFormat)
                else { return nil }

        return layout.image(base: bytes.advanced(by: Int(image.offset)),
                            bytesPerRow: Int(image.bytesPerRow),
                            bytesPerImage: Int(image.bytesPerImage))
    }

    private func reformattedTexture() -> TXRTexture? {
        guard let texture = TXRTexture(dataSourceProvider: TextureProviderShim(container)) else { return nil }

        // The source's sRGB-ness picks the target, so the transcode doesn't shift gamma
        let target: RenditionTextureInfo.PixelFormat =
            TXRPixelFormatInfo.isSRGB(textureInfo.pixelFormat) ? .rgba8Unorm_srgb : .rgba8Unorm

        // `reformat` returns void and fails only through its error out-param, so Swift doesn't import it as `throws`
        var error: NSError?
        texture.reformat(
            target.rawValue,
            gammaDegamma: false,
            bufferAllocator: TXRDefaultBufferAllocator(),
            error: &error
        )
        guard error == nil else { return nil }

        return texture
    }

}


private final class TextureProviderShim: NSObject, TXRDataSourceProvider {

    private let container: any TextureContainer
    private let allocator = TXRDefaultBufferAllocator()

    init(_ container: any TextureContainer) {
        self.container = container
    }

    func provideTextureInfo() -> Any? {
        container.provideTextureInfo()
    }

    @objc(provideImageInfoAtLevel:element:face:)
    func provideImageInfo(atLevel level: UInt64, element: UInt64, face: UInt64) -> Any? {
        container.provideImageInfo(atLevel: level, element: element, face: face, withBufferAllocator: allocator)
    }

}


private struct PixelLayout {

    let format: UInt64
    let bytesPerPixel: Int
    let components: Int
    let bytesPerComponent: Int
    let isFloat: Bool
    let hasAlpha: Bool

    private var colorSpaceName: CFString {
        if components >= 3 {
            return isFloat ? CGColorSpace.extendedLinearSRGB : CGColorSpace.sRGB
        }
        return isFloat ? CGColorSpace.extendedLinearGray : CGColorSpace.linearGray
    }

    private var bitmapInfo: CGBitmapInfo {
        let alpha: CGImageAlphaInfo
        if hasAlpha {
            alpha = .premultipliedLast
        }
        else {
            alpha = components >= 3 ? .noneSkipLast : .none
        }

        var info: CGBitmapInfo = isFloat ? .floatComponents : []
        switch bytesPerComponent {
            case 2: info.formUnion(.byteOrder16Little)
            case 4: info.formUnion(.byteOrder32Little)
            default: break
        }
        info.formUnion(CGBitmapInfo(rawValue: alpha.rawValue))
        return info
    }

    init?(format: UInt64) {
        guard format.isSizable else { return nil }

        self.format = format
        bytesPerPixel = Int(TXRPixelFormatInfo.pixelBytes(format))
        components = Int(TXRPixelFormatInfo.componentsPerPixel(format))
        guard bytesPerPixel > 0, components > 0, bytesPerPixel % components == 0 else { return nil }

        bytesPerComponent = bytesPerPixel / components
        isFloat = TXRPixelFormatInfo.isFloat(format)
        hasAlpha = TXRPixelFormatInfo.hasAlpha(format)
        guard bytesPerComponent == 1 || bytesPerComponent == 2 || (isFloat && bytesPerComponent == 4)
                else { return nil }
    }

    func image(base: UnsafeMutableRawPointer, bytesPerRow: Int, bytesPerImage: Int) -> CGImage? {
        guard bytesPerRow > 0, bytesPerImage > 0 else { return nil }

        let width = bytesPerRow / bytesPerPixel
        let height = bytesPerImage / bytesPerRow
        guard width > 0, height > 0 else { return nil }

        // Two-channel 8-bit has no CGImage layout of its own and has to be expanded
        if components == 2, bytesPerComponent == 1 {
            let isSigned = format == RenditionTextureInfo.PixelFormat.rg8Snorm.rawValue
            return Self.expandedRG(
                base: base,
                width: width,
                height: height,
                bytesPerRow: bytesPerRow,
                isSigned: isSigned
            )
        }

        guard let space = CGColorSpace(name: colorSpaceName) else { return nil }

        return CGImage.fromPixels(
            Data(bytes: base, count: bytesPerRow * height),
            width: width,
            height: height,
            bitsPerComponent: bytesPerComponent * 8,
            bitsPerPixel: bytesPerPixel * 8,
            bytesPerRow: bytesPerRow,
            space: space,
            bitmapInfo: bitmapInfo
        )
    }

    private static func expandedRG(
        base: UnsafeMutableRawPointer,
        width: Int,
        height: Int,
        bytesPerRow: Int,
        isSigned: Bool
    ) -> CGImage? {
        let outRow = width * 4
        var rgba = [UInt8](repeating: 0, count: outRow * height)
        rgba.withUnsafeMutableBufferPointer { buf in
            for y in 0 ..< height {
                let src = base.advanced(by: y * bytesPerRow).assumingMemoryBound(to: UInt8.self)
                let dst = buf.baseAddress! + y * outRow
                for x in 0 ..< width {
                    var r = src[x * 2]
                    var g = src[x * 2 + 1]
                    if isSigned { r ^= 0x80; g ^= 0x80 }
                    dst[x * 4]     = r
                    dst[x * 4 + 1] = g
                    dst[x * 4 + 2] = 255
                    dst[x * 4 + 3] = 255
                }
            }
        }

        let bitmapInfo = CGBitmapInfo(
            rawValue: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.noneSkipLast.rawValue
        )

        return CGImage.fromPixels(
            Data(rgba),
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: outRow,
            space: .sRGBSpace,
            bitmapInfo: bitmapInfo
        )
    }

}


private extension CGImage {

    static func fromPixels(
        _ data: Data,
        width: Int,
        height: Int,
        bitsPerComponent: Int,
        bitsPerPixel: Int,
        bytesPerRow: Int,
        space: CGColorSpace,
        bitmapInfo: CGBitmapInfo
    ) -> CGImage? {
        guard let provider = CGDataProvider(data: data as CFData) else { return nil }
        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: bitsPerComponent,
            bitsPerPixel: bitsPerPixel,
            bytesPerRow: bytesPerRow,
            space: space,
            bitmapInfo: bitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        )
    }

}


private extension UInt64 {

    var isSizable: Bool {
        !TXRPixelFormatInfo.isCompressed(self) && self != 90 && self != 91
            && sizedPixelFormats.contains(self)
    }

}

private let sizedPixelFormats: Set<UInt64> = [
    1, 10, 11, 12, 13, 14, 20, 22, 23, 24, 25, 30, 31, 32, 33, 34, 40, 41, 42, 43,
    53, 54, 55, 60, 62, 63, 64, 65, 70, 71, 72, 73, 74, 80, 81, 90, 91, 92, 93,
    103, 104, 105, 110, 112, 113, 114, 115, 123, 124, 125, 552, 553, 554, 555,
]
