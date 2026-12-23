struct PixelBlockHeader: BinaryLayout, Equatable, Sendable {

    static let tag = "CELM".fourCC

    static let proKitTag = "PELM".fourCC

    var tag: UInt32

    var flags: UInt32
    var compression: UInt32

    var length: UInt32


    // MARK: - Lifecycle

    init(tag: UInt32 = PixelBlockHeader.tag, flags: UInt32 = 0, compression: UInt32, length: UInt32) {
        self.tag = tag
        self.flags = flags
        self.compression = compression
        self.length = length
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        flags = try reader.read()
        compression = try reader.read()
        length = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(flags)
        writer.write(compression)
        writer.write(length)
    }

}
