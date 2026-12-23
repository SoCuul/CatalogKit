struct FontSizeRow: BinaryLayout, Equatable, Sendable {

    var pointSize: Float32


    // MARK: - Lifecycle

    init(pointSize: Float32) {
        self.pointSize = pointSize
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        pointSize = try reader.readFloat32()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(pointSize)
    }

}
