struct RecognitionObjectChunk: BinaryLayout, Equatable, Sendable {

    static let scalarCount = 16

    var reserved: UInt32

    // A 4×4 matrix column by column, translation last
    var matrix: [Float32]


    // MARK: - Lifecycle

    init(reserved: UInt32 = 0, matrix: [Float32]) {
        self.reserved = reserved
        self.matrix = matrix
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        reserved = try reader.read()

        var matrix: [Float32] = []
        for _ in 0 ..< Self.scalarCount {
            matrix.append(try reader.readFloat32())
        }
        self.matrix = matrix
    }

    func write(to writer: inout ByteWriter) {
        writer.write(reserved)
        for scalar in matrix { writer.write(scalar) }
    }

}
