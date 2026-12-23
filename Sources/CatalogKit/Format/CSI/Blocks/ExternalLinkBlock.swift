struct ExternalLinkBlock: BinaryLayout, Equatable, Sendable {

    struct Entry: BinaryLayout, Equatable, Sendable {

        var tag: UInt32

        var string: LengthPrefixedString

        init(tag: UInt32 = CSIInfoTag.externalLink.rawValue, string: LengthPrefixedString) {
            self.tag = tag
            self.string = string
        }

        init(from reader: inout ByteReader) throws(FormatError) {
            tag = try reader.read()
            string = try reader.read()
        }

        func write(to writer: inout ByteWriter) {
            writer.write(tag)
            writer.write(string)
        }

    }


    // MARK: -

    static let tag = "EXLK".fourCC

    var tag: UInt32
    var reserved: UInt32

    // The identifier first, then one entry per tag. Empty when the block holds nothing.
    var entries: [Entry]


    // MARK: - Lifecycle

    init(tag: UInt32 = ExternalLinkBlock.tag, reserved: UInt32 = 0, entries: [Entry]) {
        self.tag = tag
        self.reserved = reserved
        self.entries = entries
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        reserved = try reader.read()

        let start = reader.offset
        let tagCount: Int32 = try reader.read()
        guard tagCount >= -1 else {
            throw reader.invalid("a tag count of \(tagCount)", at: start)
        }

        entries = try reader.readArray(count: Int(tagCount) + 1)
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(reserved)
        writer.write(Int32(truncatingIfNeeded: entries.count - 1))
        writer.write(entries)
    }

}
