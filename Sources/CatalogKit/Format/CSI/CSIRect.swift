struct CSIRect: BinaryLayout, Equatable, Sendable {

    var x: Int32
    var y: Int32
    var width: UInt32
    var height: UInt32


    // MARK: - Lifecycle

    init(x: Int32, y: Int32, width: UInt32, height: UInt32) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        x = try reader.read()
        y = try reader.read()
        width = try reader.read()
        height = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(x)
        writer.write(y)
        writer.write(width)
        writer.write(height)
    }

}
