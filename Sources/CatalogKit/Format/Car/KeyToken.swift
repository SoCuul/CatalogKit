struct KeyToken: BinaryLayout, Equatable, Hashable, Sendable {

    var attribute: UInt16

    var value: UInt16


    // MARK: - Lifecycle

    init(attribute: UInt16, value: UInt16) {
        self.attribute = attribute
        self.value = value
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        attribute = try reader.read()
        value = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(attribute)
        writer.write(value)
    }

}
