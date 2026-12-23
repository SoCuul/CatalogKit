struct CompositingChunk: BinaryLayout, Equatable, Sendable {

    var blendMode: UInt32
    var opacity: Float32


    // MARK: - Lifecycle

    init(blendMode: UInt32 = 0, opacity: Float32 = 1) {
        self.blendMode = blendMode
        self.opacity = opacity
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        blendMode = try reader.read()
        opacity = try reader.readFloat32()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(blendMode)
        writer.write(opacity)
    }

}
