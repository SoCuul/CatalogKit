struct LayerReferencesChunk: BinaryLayout, Equatable, Sendable {

    struct Layer: BinaryLayout, Equatable, Sendable {

        var reserved: UInt32
        var frame: CSIRect
        var blendMode: UInt32
        var opacity: Float32
        var key: LinkKey

        init(reserved: UInt32 = 0, frame: CSIRect, blendMode: UInt32 = 0, opacity: Float32 = 1, key: LinkKey) {
            self.reserved = reserved
            self.frame = frame
            self.blendMode = blendMode
            self.opacity = opacity
            self.key = key
        }

        init(from reader: inout ByteReader) throws(FormatError) {
            reserved = try reader.read()
            frame = try reader.read()
            blendMode = try reader.read()
            opacity = try reader.readFloat32()
            key = try reader.read()
        }

        func write(to writer: inout ByteWriter) {
            writer.write(reserved)
            writer.write(frame)
            writer.write(blendMode)
            writer.write(opacity)
            writer.write(key)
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
