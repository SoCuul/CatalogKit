struct LayerRefractionChunk: BinaryLayout, Equatable, Sendable {

    struct Layer: BinaryLayout, Equatable, Sendable {

        var strength: Float32
        var height: Float32
        var reserved: UInt32

        init(strength: Float32 = 0, height: Float32 = 0, reserved: UInt32 = 0) {
            self.strength = strength
            self.height = height
            self.reserved = reserved
        }

        init(from reader: inout ByteReader) throws(FormatError) {
            strength = try reader.readFloat32()
            height = try reader.readFloat32()
            reserved = try reader.read()
        }

        func write(to writer: inout ByteWriter) {
            writer.write(strength)
            writer.write(height)
            writer.write(reserved)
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
