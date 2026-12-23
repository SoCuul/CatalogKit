struct FontRow: BinaryLayout, Equatable, Sendable {

    static let nameLength = 128

    var postScriptName: PaddedString
    var baselineOffset: Float32


    // MARK: - Lifecycle

    init(postScriptName: PaddedString, baselineOffset: Float32) {
        self.postScriptName = postScriptName
        self.baselineOffset = baselineOffset
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        postScriptName = try reader.read(length: Self.nameLength)
        baselineOffset = try reader.readFloat32()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(postScriptName)
        writer.write(baselineOffset)
    }

}
