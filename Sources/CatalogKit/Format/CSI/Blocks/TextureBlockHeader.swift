struct TextureBlockHeader: BinaryLayout, Equatable, Sendable {

    static let tag = "TXTR".fourCC

    // CoreUI treats only this value as a cube map. A flat texture stores 1
    static let cubeTextureType: UInt16 = 5

    var tag: UInt32
    var version: UInt32

    var pixelFormat: UInt32
    var reserved: UInt32
    var arrayLength: UInt32
    var textureType: UInt16
    var mipmapLevelCount: UInt16

    var isCubeMap: Bool { textureType == Self.cubeTextureType }


    // MARK: - Lifecycle

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        version = try reader.read()
        pixelFormat = try reader.read()
        reserved = try reader.read()
        arrayLength = try reader.read()
        textureType = try reader.read()
        mipmapLevelCount = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(version)
        writer.write(pixelFormat)
        writer.write(reserved)
        writer.write(arrayLength)
        writer.write(textureType)
        writer.write(mipmapLevelCount)
    }

}
