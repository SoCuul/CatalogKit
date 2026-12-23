struct LayerLightingChunk: BinaryLayout, Equatable, Sendable {

    struct Layer: BinaryLayout, Equatable, Sendable {

        var flags: UInt32
        var blurStrength: Float32

        var fillName: LengthPrefixedString

        init(flags: UInt32 = 0, blurStrength: Float32 = 0, fillName: LengthPrefixedString) {
            self.flags = flags
            self.blurStrength = blurStrength
            self.fillName = fillName
        }

        init(from reader: inout ByteReader) throws(FormatError) {
            flags = try reader.read()
            blurStrength = try reader.readFloat32()
            fillName = try reader.read()
        }

        func write(to writer: inout ByteWriter) {
            writer.write(flags)
            writer.write(blurStrength)
            writer.write(fillName)
        }

    }


    // MARK: -

    var reserved: UInt32
    var layers: [Layer]


    // MARK: - Lifecycle

    init(reserved: UInt32 = 0, layers: [Layer]) {
        self.reserved = reserved
        self.layers = layers
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        let count: UInt32 = try reader.read()
        reserved = try reader.read()
        layers = try reader.readArray(count: Int(count))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(UInt32(truncatingIfNeeded: layers.count))
        writer.write(reserved)
        writer.write(layers)
    }

}
