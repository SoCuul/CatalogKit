import CQuartzCore
import Foundation

extension CSIRecord {

    static let micaUTI = "com.apple.coreanimation-archive"

    private static let fixedHeaderLength = 180

    var byteCount: Int {
        Self.fixedHeaderLength
            + header.bitmapEndOffsets.count * MemoryLayout<UInt32>.size
            + Int(header.infoListLength)
            + payload.count
    }

    var utiIdentifier: String? {
        for chunk in infoList.chunks {
            guard case .uti(let uti) = chunk else { continue }

            return uti.identifier.string
        }

        return nil
    }

    var hasPhysicalSize: Bool {
        for chunk in infoList.chunks {
            guard case .physicalSize(let size) = chunk else { continue }

            return size.width != 0 || size.height != 0
        }

        return false
    }


    // MARK: - Payload

    var pixelBlockHeader: PixelBlockHeader? {
        guard var reader = payloadReader(openingOn: [PixelBlockHeader.tag, PixelBlockHeader.proKitTag]) else {
            return nil
        }

        return try? reader.read(PixelBlockHeader.self)
    }

    var rawDataBlock: RawDataBlock? {
        guard var reader = payloadReader(openingOn: [RawDataBlock.tag]) else { return nil }

        return try? reader.read(RawDataBlock.self)
    }

    var textureBlockHeader: TextureBlockHeader? {
        guard var reader = payloadReader(openingOn: [TextureBlockHeader.tag]) else { return nil }

        return try? reader.read(TextureBlockHeader.self)
    }

    var rawData: Data? {
        guard let block = rawDataBlock else { return nil }
        guard block.compressed != 0 else { return block.data }

        return try? (block.data as NSData).decompressed(using: .lzfse) as Data
    }

    private func payloadReader(openingOn tags: [UInt32]) -> ByteReader? {
        for byteOrder in [ByteOrder.little, .big] {
            var reader = ByteReader(payload, byteOrder: byteOrder)
            guard let tag = try? reader.read(UInt32.self), tags.contains(tag) else { continue }

            return ByteReader(payload, byteOrder: byteOrder)
        }

        return nil
    }


    // MARK: - Mica

    var holdsMicaArchive: Bool {
        let uti = utiIdentifier ?? ""
        guard uti != Self.micaUTI else { return true }
        guard uti.isEmpty, let data = rawData else { return false }

        return (try? CAPackage(data: data, type: kCAPackageTypeArchive, options: nil)) != nil
    }

}
