struct BOMBlockIndex: BinaryLayout, Equatable, Sendable {

    struct Range: BinaryLayout, Equatable, Sendable {

        var offset: UInt32
        var length: UInt32

        init(offset: UInt32, length: UInt32) {
            self.offset = offset
            self.length = length
        }

        init(from reader: inout ByteReader) throws(FormatError) {
            offset = try reader.read()
            length = try reader.read()
        }

        func write(to writer: inout ByteWriter) {
            writer.write(offset)
            writer.write(length)
        }

    }


    // MARK: -

    var ranges: [Range]


    // MARK: - Lifecycle

    init(ranges: [Range]) {
        self.ranges = ranges
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        let count: UInt32 = try reader.read()
        ranges = try reader.readArray(count: Int(count))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(UInt32(truncatingIfNeeded: ranges.count))
        writer.write(ranges)
    }

}
