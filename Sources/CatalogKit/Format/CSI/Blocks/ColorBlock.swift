struct ColorBlock: BinaryLayout, Equatable, Sendable {

    static let tag = "COLR".fourCC

    var tag: UInt32
    var version: UInt32

    var flags: UInt32
    var components: [Float64]


    // MARK: - Lifecycle

    init(tag: UInt32 = ColorBlock.tag, version: UInt32 = 1, flags: UInt32, components: [Float64]) {
        self.tag = tag
        self.version = version
        self.flags = flags
        self.components = components
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        version = try reader.read()
        flags = try reader.read()

        let count = Int(try reader.read(UInt32.self))
        guard count <= reader.remaining / 8 else {
            throw reader.invalid("\(count) components don't fit the \(reader.remaining) bytes left")
        }

        var components: [Float64] = []
        for _ in 0 ..< count {
            components.append(try reader.readFloat64())
        }
        self.components = components
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(version)
        writer.write(flags)
        writer.write(UInt32(truncatingIfNeeded: components.count))
        for component in components { writer.write(component) }
    }

}
