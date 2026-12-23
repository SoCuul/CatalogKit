struct KeyFormatWorkaround: BinaryLayout, Equatable, Sendable {

    var attributes: [UInt32]


    // MARK: - Lifecycle

    init(attributes: [UInt32]) {
        self.attributes = attributes
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        attributes = try reader.readArray(count: reader.remaining / 4)

        guard reader.isAtEnd else {
            throw reader.invalid("\(reader.remaining) bytes past the last whole slot")
        }
    }

    func write(to writer: inout ByteWriter) {
        writer.write(attributes)
    }

}
