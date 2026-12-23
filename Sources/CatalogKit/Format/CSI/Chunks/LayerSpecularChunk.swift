struct LayerSpecularChunk: BinaryLayout, Equatable, Sendable {

    struct Layer: BinaryLayout, Equatable, Sendable {

        var hasSpecular: UInt32
        var translucency: Float32
        var shadowStyle: UInt32
        var shadowOpacity: Float32
        var specularPlacement: UInt32

        init(
            hasSpecular: UInt32 = 0,
            translucency: Float32 = 0,
            shadowStyle: UInt32 = 0,
            shadowOpacity: Float32 = 0,
            specularPlacement: UInt32 = 0
        ) {
            self.hasSpecular = hasSpecular
            self.translucency = translucency
            self.shadowStyle = shadowStyle
            self.shadowOpacity = shadowOpacity
            self.specularPlacement = specularPlacement
        }

        init(from reader: inout ByteReader) throws(FormatError) {
            hasSpecular = try reader.read()
            translucency = try reader.readFloat32()
            shadowStyle = try reader.read()
            shadowOpacity = try reader.readFloat32()
            specularPlacement = try reader.read()
        }

        func write(to writer: inout ByteWriter) {
            writer.write(hasSpecular)
            writer.write(translucency)
            writer.write(shadowStyle)
            writer.write(shadowOpacity)
            writer.write(specularPlacement)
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
