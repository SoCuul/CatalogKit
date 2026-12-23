import Foundation

extension CSIRecord {

    var isProKit: Bool { header.tag == CSIHeader.proKitTag }

    func translatedFromProKit(byteOrder: ByteOrder) -> CSIRecord? {
        var record = self
        record.header.tag = CSIHeader.tag

        let pixels = ProKitPixelBlock.coreUIForm(
            of: payload,
            width: Int(header.width),
            height: Int(header.height),
            byteOrder: byteOrder
        )
        if let pixels {
            record.payload = pixels
        }

        guard byteOrder == .big else { return record }
        guard pixels != nil, infoList.trailing.isEmpty else { return nil }

        for chunk in infoList.chunks {
            switch chunk {
                case .slices, .metrics: continue
                default: return nil
            }
        }

        return record
    }

}
