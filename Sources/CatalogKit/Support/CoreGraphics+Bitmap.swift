import Accelerate
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

extension CGContext {

    static func bitmap(
        width: Int,
        height: Int,
        colorSpace: CGColorSpace = .sRGBSpace,
        data: UnsafeMutableRawPointer? = nil
    ) -> CGContext? {
        guard width > 0, height > 0 else { return nil }
        return CGContext(
            data: data,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: data == nil ? 0 : width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
    }

    static func bitmap(size: CGSize, colorSpace: CGColorSpace = .sRGBSpace) -> CGContext? {
        bitmap(width: Int(size.width), height: Int(size.height), colorSpace: colorSpace)
    }

}


extension CGImage {

    private static let legibleDifference = 40

    // 2 GB of pixels, the most a rendition can claim and still be encoded
    private static let maxEncodableBytes = 1 << 31

    var detached: CGImage? {
        guard let context = CGContext.bitmap(width: width, height: height) else { return nil }
        context.draw(self, in: CGRect(x: 0, y: 0, width: width, height: height))
        return context.makeImage()
    }

    func hasSamePixels(as other: CGImage) -> Bool {
        if self === other { return true }

        guard width == other.width, height == other.height,
              bitsPerPixel == other.bitsPerPixel, bytesPerRow == other.bytesPerRow,
              bitmapInfo == other.bitmapInfo, colorSpace == other.colorSpace,
              let pixels = dataProvider?.data, let otherPixels = other.dataProvider?.data
                else { return false }

        return pixels as Data == otherPixels as Data
    }

    var withoutUnusedAlpha: CGImage {
        let order = bitmapInfo.intersection(.byteOrderMask)
        guard alphaInfo == .premultipliedLast || alphaInfo == .last,
              bitsPerComponent == 8, bitsPerPixel == 32,
              order == CGBitmapInfo(rawValue: 0) || order == .byteOrder32Big,
              let colorSpace, let dataProvider, let pixels = dataProvider.data as Data?
                else { return self }

        for row in 0 ..< height {
            var alpha = row * bytesPerRow + 3
            for _ in 0 ..< width {
                guard pixels[pixels.startIndex + alpha] == 255 else { return self }
                alpha += 4
            }
        }

        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
            provider: dataProvider,
            decode: nil,
            shouldInterpolate: shouldInterpolate,
            intent: renderingIntent
        ) ?? self
    }

    func resampled(to size: CGSize) -> CGImage? {
        let width = Int(size.width.rounded()), height = Int(size.height.rounded())
        guard width > 0, height > 0 else { return nil }
        guard width != self.width || height != self.height else { return self }

        guard let context = CGContext.bitmap(width: width, height: height) else { return nil }
        context.interpolationQuality = .high
        context.draw(self, in: CGRect(x: 0, y: 0, width: width, height: height))
        return context.makeImage()
    }

    func subtracting(_ background: CGImage) -> CGImage? {
        guard width == background.width, height == background.height else { return nil }

        guard var top = premultipliedSRGBBytes, let bottom = background.premultipliedSRGBBytes
                else { return nil }

        // Raw pointers and unrolled channels: this runs a million times a render, and subscripts are 10x slower
        var strongest = 0
        top.withUnsafeMutableBufferPointer { topBuffer in
            bottom.withUnsafeBufferPointer { bottomBuffer in
                guard let top = topBuffer.baseAddress, let bottom = bottomBuffer.baseAddress else { return }

                var pixel = 0
                while pixel < topBuffer.count {
                    let red = abs(Int(top[pixel]) - Int(bottom[pixel]))
                    let green = abs(Int(top[pixel + 1]) - Int(bottom[pixel + 1]))
                    let blue = abs(Int(top[pixel + 2]) - Int(bottom[pixel + 2]))
                    let clear = abs(Int(top[pixel + 3]) - Int(bottom[pixel + 3]))
                    let alpha = Swift.max(Swift.max(red, green), Swift.max(blue, clear))

                    top[pixel] = UInt8(Int(top[pixel]) * alpha / 255)
                    top[pixel + 1] = UInt8(Int(top[pixel + 1]) * alpha / 255)
                    top[pixel + 2] = UInt8(Int(top[pixel + 2]) * alpha / 255)
                    top[pixel + 3] = UInt8(alpha)

                    if alpha > strongest { strongest = alpha }
                    pixel += 4
                }
            }
        }

        guard strongest >= Self.legibleDifference else { return nil }

        return top.withUnsafeMutableBytes { buffer in
            CGContext.bitmap(width: width, height: height, data: buffer.baseAddress)?.makeImage()
        }
    }

    private var premultipliedSRGBBytes: [UInt8]? {
        guard var format = vImage_CGImageFormat(
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            colorSpace: .sRGBSpace,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        )
        else { return nil }

        // Not a CGContext draw, which is slow to dither IconRendering's half-float down
        var converted = false
        let bytes = [UInt8](unsafeUninitializedCapacity: width * height * 4) { buffer, count in
            var destination = vImage_Buffer(
                data: buffer.baseAddress,
                height: vImagePixelCount(height),
                width: vImagePixelCount(width),
                rowBytes: width * 4
            )
            let flags = vImage_Flags(kvImageNoAllocate)
            converted = vImageBuffer_InitWithCGImage(&destination, &format, nil, self, flags) == kvImageNoError
            count = converted ? buffer.count : 0
        }

        return converted ? bytes : nil
    }

    func fittedInSquare(side: Int) -> CGImage? {
        guard side > 0 else { return nil }
        guard width != side || height != side else { return self }

        return centered(in: CGSize(width: side, height: side))
    }

    func centered(in size: CGSize) -> CGImage? {
        let canvas = CGSize(width: size.width.rounded(), height: size.height.rounded())
        guard let context = CGContext.bitmap(size: canvas) else { return nil }

        let fit = min(canvas.width / CGFloat(width), canvas.height / CGFloat(height))
        let drawn = CGSize(width: CGFloat(width) * fit, height: CGFloat(height) * fit)
        context.interpolationQuality = .high
        context.draw(self, in: CGRect(
            x: (canvas.width - drawn.width) / 2,
            y: (canvas.height - drawn.height) / 2,
            width: drawn.width,
            height: drawn.height
        ))
        return context.makeImage()
    }

    func fileData(as type: UTType, properties: [CFString: Any]? = nil) -> Data? {
        let allocation = height.multipliedReportingOverflow(by: bytesPerRow)
        guard !allocation.overflow, allocation.partialValue <= Self.maxEncodableBytes else { return nil }

        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, type.identifier as CFString, 1, nil) else {
            return nil
        }

        CGImageDestinationAddImage(destination, self, properties as CFDictionary?)
        guard CGImageDestinationFinalize(destination) else { return nil }

        return output as Data
    }

}
