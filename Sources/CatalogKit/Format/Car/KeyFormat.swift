struct KeyFormat: BinaryLayout, Equatable, Sendable {

    static let tag = "kfmt".fourCC

    var tag: UInt32

    var version: UInt32

    var attributes: [UInt32]


    // MARK: - Lifecycle

    init(tag: UInt32 = KeyFormat.tag, version: UInt32 = 0, attributes: [UInt32]) {
        self.tag = tag
        self.version = version
        self.attributes = attributes
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        version = try reader.read()

        let count: UInt32 = try reader.read()
        attributes = try reader.readArray(count: Int(count))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(version)
        writer.write(UInt32(attributes.count))
        writer.write(attributes)
    }

}
