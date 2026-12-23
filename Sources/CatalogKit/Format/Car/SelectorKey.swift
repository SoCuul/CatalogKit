struct SelectorKey: BinaryLayout, Equatable, Hashable, Sendable {

    static let nameLength = 128

    var name: PaddedString


    // MARK: - Lifecycle

    init(name: PaddedString) {
        self.name = name
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        name = try reader.read(length: Self.nameLength)
    }

    func write(to writer: inout ByteWriter) {
        writer.write(name)
    }

}
