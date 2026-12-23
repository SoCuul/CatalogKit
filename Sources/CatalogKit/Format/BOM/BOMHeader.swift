struct BOMHeader: BinaryLayout, Equatable, Sendable {

    static let magic: UInt64 = 0x424F_4D53_746F_7265

    var magic: UInt64
    var version: UInt32

    var blockCount: UInt32
    var indexOffset: UInt32

    var indexLength: UInt32
    var variablesOffset: UInt32
    var variablesLength: UInt32


    // MARK: - Lifecycle

    init(
        magic: UInt64 = BOMHeader.magic,
        version: UInt32 = 1,
        blockCount: UInt32,
        indexOffset: UInt32,
        indexLength: UInt32,
        variablesOffset: UInt32,
        variablesLength: UInt32
    ) {
        self.magic = magic
        self.version = version
        self.blockCount = blockCount
        self.indexOffset = indexOffset
        self.indexLength = indexLength
        self.variablesOffset = variablesOffset
        self.variablesLength = variablesLength
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        magic = try reader.read()
        version = try reader.read()
        blockCount = try reader.read()
        indexOffset = try reader.read()
        indexLength = try reader.read()
        variablesOffset = try reader.read()
        variablesLength = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(magic)
        writer.write(version)
        writer.write(blockCount)
        writer.write(indexOffset)
        writer.write(indexLength)
        writer.write(variablesOffset)
        writer.write(variablesLength)
    }

}
