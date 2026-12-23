struct GlyphMetricsChunk: BinaryLayout, Equatable, Sendable {

    struct Size: BinaryLayout, Equatable, Sendable {

        var index: UInt32
        var pointSize: UInt32

        init(index: UInt32, pointSize: UInt32) {
            self.index = index
            self.pointSize = pointSize
        }

        init(from reader: inout ByteReader) throws(FormatError) {
            index = try reader.read()
            pointSize = try reader.read()
        }

        func write(to writer: inout ByteWriter) {
            writer.write(index)
            writer.write(pointSize)
        }

    }


    // MARK: -

    var flags: UInt32
    var referencePointSize: UInt32
    var baseline: Float32
    var capLine: Float32

    var templateVersion: Float32
    var alignmentInsetLeft: Float32
    var alignmentInsetTop: Float32
    var alignmentInsetRight: Float32
    var alignmentInsetBottom: Float32
    var sizes: [Size]


    // MARK: - Lifecycle

    init(
        flags: UInt32,
        referencePointSize: UInt32,
        baseline: Float32,
        capLine: Float32,
        templateVersion: Float32,
        alignmentInsetLeft: Float32,
        alignmentInsetTop: Float32,
        alignmentInsetRight: Float32,
        alignmentInsetBottom: Float32,
        sizes: [Size] = []
    ) {
        self.flags = flags
        self.referencePointSize = referencePointSize
        self.baseline = baseline
        self.capLine = capLine
        self.templateVersion = templateVersion
        self.alignmentInsetLeft = alignmentInsetLeft
        self.alignmentInsetTop = alignmentInsetTop
        self.alignmentInsetRight = alignmentInsetRight
        self.alignmentInsetBottom = alignmentInsetBottom
        self.sizes = sizes
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        flags = try reader.read()
        referencePointSize = try reader.read()
        baseline = try reader.readFloat32()
        capLine = try reader.readFloat32()
        templateVersion = try reader.readFloat32()
        alignmentInsetLeft = try reader.readFloat32()
        alignmentInsetTop = try reader.readFloat32()
        alignmentInsetRight = try reader.readFloat32()
        alignmentInsetBottom = try reader.readFloat32()

        let count: UInt32 = try reader.read()
        sizes = try reader.readArray(count: Int(count))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(flags)
        writer.write(referencePointSize)
        writer.write(baseline)
        writer.write(capLine)
        writer.write(templateVersion)
        writer.write(alignmentInsetLeft)
        writer.write(alignmentInsetTop)
        writer.write(alignmentInsetRight)
        writer.write(alignmentInsetBottom)
        writer.write(UInt32(truncatingIfNeeded: sizes.count))
        writer.write(sizes)
    }

}
