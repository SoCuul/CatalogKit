struct GlyphLayerInfoChunk: BinaryLayout, Equatable, Sendable {

    static let length = 12

    var version: UInt32
    var renderingMode: UInt32

    var flags: UInt32


    // MARK: - Lifecycle

    init(version: UInt32 = 1, renderingMode: UInt32 = 0, flags: UInt32 = 3) {
        self.version = version
        self.renderingMode = renderingMode
        self.flags = flags
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        version = try reader.read()
        renderingMode = try reader.read()
        flags = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(version)
        writer.write(renderingMode)
        writer.write(flags)
    }

}
