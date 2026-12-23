struct ProKitZeroCodeRow: BinaryLayout, Equatable, Sendable {

    var element: UInt32
    var part: UInt32


    // MARK: - Lifecycle

    init(element: UInt32, part: UInt32) {
        self.element = element
        self.part = part
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        element = try reader.read()
        part = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(element)
        writer.write(part)
    }

}
