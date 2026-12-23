struct InternalLinkBlock: BinaryLayout, Equatable, Sendable {

    static let tag = "INLK".fourCC

    var tag: UInt32
    var reserved: UInt32

    var frame: CSIRect
    var slicingLayout: UInt16
    var key: LinkKey


    // MARK: - Lifecycle

    init(
        tag: UInt32 = InternalLinkBlock.tag,
        reserved: UInt32 = 0,
        frame: CSIRect,
        slicingLayout: UInt16,
        key: LinkKey
    ) {
        self.tag = tag
        self.reserved = reserved
        self.frame = frame
        self.slicingLayout = slicingLayout
        self.key = key
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        reserved = try reader.read()
        frame = try reader.read()
        slicingLayout = try reader.read()
        key = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(reserved)
        writer.write(frame)
        writer.write(slicingLayout)
        writer.write(key)
    }

}
