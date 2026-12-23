struct ProKitKey: BinaryLayout, Equatable, Hashable, Sendable {

    var slots: [UInt16]


    // MARK: - Lifecycle

    init(slots: [UInt16]) {
        self.slots = slots
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        guard reader.remaining % 2 == 0 else {
            throw reader.invalid("a key of \(reader.remaining) bytes isn't whole slots")
        }

        slots = try reader.readArray(count: reader.remaining / 2)
    }

    func write(to writer: inout ByteWriter) {
        writer.write(slots)
    }

}
