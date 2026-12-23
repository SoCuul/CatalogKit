struct LengthPrefixedString: BinaryLayout, Equatable, Sendable {

    var bytes: PaddedString


    // MARK: - Lifecycle

    init(bytes: PaddedString) {
        self.bytes = bytes
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        let length: UInt32 = try reader.read()
        bytes = try reader.read(length: Int(length))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(UInt32(truncatingIfNeeded: bytes.bytes.count))
        writer.write(bytes)
    }

}
