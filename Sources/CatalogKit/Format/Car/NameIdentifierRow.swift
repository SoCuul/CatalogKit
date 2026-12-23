struct NameIdentifierRow: BinaryLayout, Equatable, Hashable, Sendable {

    var identifier: UInt16


    // MARK: - Lifecycle

    init(identifier: UInt16) {
        self.identifier = identifier
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        identifier = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(identifier)
    }

}
