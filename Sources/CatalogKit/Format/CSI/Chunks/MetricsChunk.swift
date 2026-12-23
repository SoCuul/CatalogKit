struct MetricsChunk: BinaryLayout, Equatable, Sendable {

    struct Entry: BinaryLayout, Equatable, Sendable {

        var left: Int32
        var top: Int32
        var right: Int32
        var bottom: Int32
        var width: Int32
        var height: Int32

        init(left: Int32, top: Int32, right: Int32, bottom: Int32, width: Int32, height: Int32) {
            self.left = left
            self.top = top
            self.right = right
            self.bottom = bottom
            self.width = width
            self.height = height
        }

        init(from reader: inout ByteReader) throws(FormatError) {
            left = try reader.read()
            top = try reader.read()
            right = try reader.read()
            bottom = try reader.read()
            width = try reader.read()
            height = try reader.read()
        }

        func write(to writer: inout ByteWriter) {
            writer.write([left, top, right, bottom, width, height])
        }

    }


    // MARK: -

    var entries: [Entry]


    // MARK: - Lifecycle

    init(entries: [Entry]) {
        self.entries = entries
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        let count: UInt32 = try reader.read()
        entries = try reader.readArray(count: Int(count))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(UInt32(truncatingIfNeeded: entries.count))
        writer.write(entries)
    }

}
