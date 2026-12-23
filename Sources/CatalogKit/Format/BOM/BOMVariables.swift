struct BOMVariables: BinaryLayout, Equatable, Sendable {

    struct Variable: BinaryLayout, Equatable, Sendable {

        var blockIndex: UInt32

        var name: PaddedString

        init(blockIndex: UInt32, name: PaddedString) {
            self.blockIndex = blockIndex
            self.name = name
        }

        init(from reader: inout ByteReader) throws(FormatError) {
            blockIndex = try reader.read()

            let length: UInt8 = try reader.read()
            name = try reader.read(length: Int(length))
        }

        func write(to writer: inout ByteWriter) {
            writer.write(blockIndex)
            writer.write(UInt8(truncatingIfNeeded: name.bytes.count))
            writer.write(name)
        }

    }


    // MARK: -

    var variables: [Variable]


    // MARK: - Lifecycle

    init(variables: [Variable]) {
        self.variables = variables
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        let count: UInt32 = try reader.read()
        variables = try reader.readArray(count: Int(count))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(UInt32(truncatingIfNeeded: variables.count))
        writer.write(variables)
    }

}
