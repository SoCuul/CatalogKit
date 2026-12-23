struct BOMTreeHeader: BinaryLayout, Equatable, Sendable {

    struct KeyLayout: BinaryLayout, Equatable, Sendable {

        var keySize: UInt32
        var reserved: UInt32

        init(keySize: UInt32, reserved: UInt32 = 0) {
            self.keySize = keySize
            self.reserved = reserved
        }

        init(from reader: inout ByteReader) throws(FormatError) {
            keySize = try reader.read()
            reserved = try reader.read()
        }

        func write(to writer: inout ByteWriter) {
            writer.write(keySize)
            writer.write(reserved)
        }

    }


    // MARK: -

    static let magic = "tree".fourCC
    static let variableKeySize: UInt32 = 0xFFFF_FFFF

    var magic: UInt32
    var version: UInt32

    var rootPage: UInt32

    var pageSize: UInt32
    var entryCount: UInt32

    var flags: UInt8

    var keyLayout: KeyLayout?

    var inlineKeySize: Int? {
        guard let keySize = keyLayout?.keySize, keySize != 0, keySize != Self.variableKeySize else { return nil }
        return Int(keySize)
    }


    // MARK: - Lifecycle

    init(
        magic: UInt32 = BOMTreeHeader.magic,
        version: UInt32 = 1,
        rootPage: UInt32,
        pageSize: UInt32 = 4096,
        entryCount: UInt32,
        flags: UInt8 = 0,
        keyLayout: KeyLayout?
    ) {
        self.magic = magic
        self.version = version
        self.rootPage = rootPage
        self.pageSize = pageSize
        self.entryCount = entryCount
        self.flags = flags
        self.keyLayout = keyLayout
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        magic = try reader.read()
        version = try reader.read()
        rootPage = try reader.read()
        pageSize = try reader.read()
        entryCount = try reader.read()
        flags = try reader.read()
        keyLayout = reader.remaining >= 8 ? try reader.read() : nil
    }

    func write(to writer: inout ByteWriter) {
        writer.write(magic)
        writer.write(version)
        writer.write(rootPage)
        writer.write(pageSize)
        writer.write(entryCount)
        writer.write(flags)
        if let keyLayout { writer.write(keyLayout) }
    }

}
