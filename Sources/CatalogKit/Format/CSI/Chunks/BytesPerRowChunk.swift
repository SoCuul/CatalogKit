struct BytesPerRowChunk: BinaryLayout, Equatable, Sendable {

    var bytesPerRow: UInt32


    // MARK: - Lifecycle

    init(bytesPerRow: UInt32) {
        self.bytesPerRow = bytesPerRow
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        bytesPerRow = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(bytesPerRow)
    }

}
