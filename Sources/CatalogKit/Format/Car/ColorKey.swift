struct ColorKey: BinaryLayout, Equatable, Hashable, Sendable {

    static let nameLength = 128

    var look: UInt32

    var name: PaddedString


    // MARK: - Lifecycle

    init(look: UInt32 = 0, name: PaddedString) {
        self.look = look
        self.name = name
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        look = try reader.read()
        name = try reader.read(length: Self.nameLength)
    }

    func write(to writer: inout ByteWriter) {
        writer.write(look)
        writer.write(name)
    }

}
