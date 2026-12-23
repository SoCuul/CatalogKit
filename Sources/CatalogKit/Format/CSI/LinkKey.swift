struct LinkKey: BinaryLayout, Equatable, Sendable {

    var tokens: [KeyToken]


    // MARK: - Lifecycle

    init(tokens: [KeyToken]) {
        self.tokens = tokens
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        let start = reader.offset
        let length = Int(try reader.read(UInt32.self))
        guard length >= 4, length % 4 == 0 else {
            throw reader.invalid("a key of \(length) bytes has no room for whole tokens and a terminator", at: start)
        }

        tokens = try reader.readArray(count: length / 4 - 1)

        let terminator: UInt32 = try reader.read()
        guard terminator == 0 else {
            throw reader.invalid("the key doesn't end on a zero pair", at: reader.offset - 4)
        }
    }

    func write(to writer: inout ByteWriter) {
        writer.write(UInt32(truncatingIfNeeded: tokens.count * 4 + 4))
        writer.write(tokens)
        writer.write(UInt32(0))
    }

}
