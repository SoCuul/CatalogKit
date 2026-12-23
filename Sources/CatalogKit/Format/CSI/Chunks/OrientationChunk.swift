struct OrientationChunk: BinaryLayout, Equatable, Sendable {

    var orientation: UInt32


    // MARK: - Lifecycle

    init(orientation: UInt32) {
        self.orientation = orientation
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        orientation = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(orientation)
    }

}
