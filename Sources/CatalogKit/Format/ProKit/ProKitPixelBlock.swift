import Foundation

enum ProKitPixelBlock {

    private enum Compression: UInt32 {
        case none = 0
        case runLength = 1
    }


    // MARK: -

    private static let headerLength = 16
    private static let compressionOffset = 8
    private static let lengthOffset = 12

    // A run word counts pixels in its low 24 bits, and its top bit marks one pixel repeated
    private static let runCountMask: UInt32 = 0xff_ffff
    private static let repeatedRun: UInt32 = 0x8000_0000

    static func coreUIForm(of block: Data, width: Int, height: Int, byteOrder: ByteOrder) -> Data? {
        guard let layout = layout(of: block, width: width, height: height, byteOrder: byteOrder) else { return nil }

        var bytes = [UInt8](block)
        if byteOrder == .big {
            for offset in layout.structure {
                bytes[offset ..< offset + 4].reverse()
            }
        }
        for offset in layout.pixels {
            bytes[offset ..< offset + 4].reverse()
        }

        withUnsafeBytes(of: PixelBlockHeader.tag.littleEndian) { tag in
            bytes.replaceSubrange(0 ..< 4, with: tag)
        }
        return Data(bytes)
    }

    private static func layout(
        of block: Data,
        width: Int,
        height: Int,
        byteOrder: ByteOrder
    ) -> (structure: [Int], pixels: [Int])? {
        func word(_ offset: Int) -> UInt32? {
            guard offset >= 0, offset + 4 <= block.count else { return nil }

            let raw = block.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: offset, as: UInt32.self) }
            return byteOrder == .big ? UInt32(bigEndian: raw) : UInt32(littleEndian: raw)
        }

        guard word(0) == PixelBlockHeader.proKitTag,
              let compression = word(compressionOffset).flatMap(Compression.init),
              let length = word(lengthOffset).map(Int.init),
              headerLength + length <= block.count
                else { return nil }

        let start = headerLength
        let end = start + length
        var structure = Array(stride(from: 0, to: start, by: 4))
        var pixels: [Int] = []

        switch compression {
            case .none:
                guard length == width * height * 4 else { return nil }

                pixels = Array(stride(from: start, to: end, by: 4))

            case .runLength:
                // 4, the width and height, then each row's offset to its runs
                guard word(start) == 4,
                      word(start + 4) == UInt32(truncatingIfNeeded: width),
                      word(start + 8) == UInt32(truncatingIfNeeded: height)
                        else { return nil }

                let rowOffsets = start + 12
                structure += stride(from: start, to: rowOffsets + 4 * height, by: 4)

                // Rows that repeat share one run list, which must only be swapped once
                var visited = Set<Int>()
                for row in 0 ..< height {
                    guard let offset = word(rowOffsets + 4 * row) else { return nil }
                    guard visited.insert(Int(offset)).inserted else { continue }

                    var cursor = start + Int(offset)
                    var x = 0
                    while x < width {
                        guard let run = word(cursor), run & runCountMask > 0 else { return nil }

                        let count = Int(run & runCountMask)
                        let pixelCount = run & ~runCountMask == repeatedRun ? 1 : count
                        structure.append(cursor)
                        pixels += (0 ..< pixelCount).map { cursor + 4 + 4 * $0 }
                        cursor += 4 + 4 * pixelCount
                        x += count
                    }
                    guard x == width, cursor <= end else { return nil }
                }
        }

        return (structure, pixels)
    }

}
