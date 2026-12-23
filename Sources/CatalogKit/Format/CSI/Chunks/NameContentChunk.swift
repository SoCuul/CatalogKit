struct NameContentChunk: BinaryLayout, Equatable, Sendable {

    var reserved: UInt32
    var names: [LengthPrefixedString]


    // MARK: - Lifecycle

    init(reserved: UInt32 = 0, names: [LengthPrefixedString]) {
        self.reserved = reserved
        self.names = names
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        let count: UInt32 = try reader.read()
        reserved = try reader.read()
        names = try reader.readArray(count: Int(count))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(UInt32(truncatingIfNeeded: names.count))
        writer.write(reserved)
        writer.write(names)
    }

}
