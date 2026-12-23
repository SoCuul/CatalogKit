struct BitmapIndexRow: BinaryLayout, Equatable, Sendable {

    var version: UInt32
    var reserved: UInt32

    var payloadLength: UInt32

    var masks: [Int32]


    // MARK: - Lifecycle

    init(version: UInt32 = 1, reserved: UInt32 = 0, masks: [Int32]) {
        self.version = version
        self.reserved = reserved
        self.payloadLength = UInt32(truncatingIfNeeded: 4 * masks.count + 4)
        self.masks = masks
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        version = try reader.read()
        reserved = try reader.read()
        payloadLength = try reader.read()

        let count: UInt32 = try reader.read()
        masks = try reader.readArray(count: Int(count))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(version)
        writer.write(reserved)
        writer.write(payloadLength)
        writer.write(UInt32(masks.count))
        writer.write(masks)
    }

}
