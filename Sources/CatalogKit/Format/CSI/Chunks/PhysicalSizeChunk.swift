struct PhysicalSizeChunk: BinaryLayout, Equatable, Sendable {

    var reserved: UInt32
    var width: Float32
    var height: Float32


    // MARK: - Lifecycle

    init(reserved: UInt32 = 0, width: Float32, height: Float32) {
        self.reserved = reserved
        self.width = width
        self.height = height
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        reserved = try reader.read()
        width = try reader.readFloat32()
        height = try reader.readFloat32()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(reserved)
        writer.write(width)
        writer.write(height)
    }

}
