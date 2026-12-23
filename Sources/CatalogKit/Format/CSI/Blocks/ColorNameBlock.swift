struct ColorNameBlock: BinaryLayout, Equatable, Sendable {

    var tag: UInt32
    var version: UInt32

    var name: LengthPrefixedString


    // MARK: - Lifecycle

    init(tag: UInt32 = ColorBlock.tag, version: UInt32 = 1, name: LengthPrefixedString) {
        self.tag = tag
        self.version = version
        self.name = name
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        version = try reader.read()
        name = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(version)
        writer.write(name)
    }

}
