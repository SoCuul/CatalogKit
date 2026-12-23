struct UTIChunk: BinaryLayout, Equatable, Sendable {

    var reserved: UInt32

    var identifier: PaddedString


    // MARK: - Lifecycle

    init(reserved: UInt32 = 0, identifier: PaddedString) {
        self.reserved = reserved
        self.identifier = identifier
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        let length: UInt32 = try reader.read()
        reserved = try reader.read()
        identifier = try reader.read(length: Int(length))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(UInt32(truncatingIfNeeded: identifier.bytes.count))
        writer.write(reserved)
        writer.write(identifier)
    }

}
