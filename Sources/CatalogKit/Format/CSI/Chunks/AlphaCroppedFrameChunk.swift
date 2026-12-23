struct AlphaCroppedFrameChunk: BinaryLayout, Equatable, Sendable {

    var tag: UInt32
    var reserved: UInt32
    var uncroppedWidth: UInt32
    var uncroppedHeight: UInt32
    var croppedFrame: CSIRect


    // MARK: - Lifecycle

    init(
        tag: UInt32 = CSIInfoTag.alphaCroppedFrame.rawValue,
        reserved: UInt32 = 0,
        uncroppedWidth: UInt32,
        uncroppedHeight: UInt32,
        croppedFrame: CSIRect
    ) {
        self.tag = tag
        self.reserved = reserved
        self.uncroppedWidth = uncroppedWidth
        self.uncroppedHeight = uncroppedHeight
        self.croppedFrame = croppedFrame
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        reserved = try reader.read()
        uncroppedWidth = try reader.read()
        uncroppedHeight = try reader.read()
        croppedFrame = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(reserved)
        writer.write(uncroppedWidth)
        writer.write(uncroppedHeight)
        writer.write(croppedFrame)
    }

}
