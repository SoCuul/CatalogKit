struct ColorRow: BinaryLayout, Equatable, Sendable {

    var version: UInt32

    var flags: UInt32

    var color: BGRA


    // MARK: - Lifecycle

    init(version: UInt32 = 1, flags: UInt32 = 0, color: BGRA) {
        self.version = version
        self.flags = flags
        self.color = color
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        version = try reader.read()
        flags = try reader.read()
        color = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(version)
        writer.write(flags)
        writer.write(color)
    }

}
