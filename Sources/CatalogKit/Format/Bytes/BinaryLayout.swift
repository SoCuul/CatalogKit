protocol BinaryLayout {

    init(from reader: inout ByteReader) throws(FormatError)

    func write(to writer: inout ByteWriter)

}


enum ByteOrder: Sendable {
    case little
    case big
}
