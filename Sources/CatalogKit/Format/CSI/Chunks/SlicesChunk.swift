struct SlicesChunk: BinaryLayout, Equatable, Sendable {

    var rects: [CSIRect]


    // MARK: - Lifecycle

    init(rects: [CSIRect]) {
        self.rects = rects
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        let count: UInt32 = try reader.read()
        rects = try reader.readArray(count: Int(count))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(UInt32(truncatingIfNeeded: rects.count))
        writer.write(rects)
    }

}
