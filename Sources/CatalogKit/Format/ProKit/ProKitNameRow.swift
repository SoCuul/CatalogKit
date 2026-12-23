struct ProKitNameRow: BinaryLayout, Equatable, Sendable {

    var identifier: PaddedString

    var displayName: PaddedString


    // MARK: - Lifecycle

    init(identifier: PaddedString, displayName: PaddedString) {
        self.identifier = identifier
        self.displayName = displayName
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        let identifierLength: UInt32 = try reader.read()
        let displayNameLength: UInt32 = try reader.read()
        identifier = try reader.read(length: Int(identifierLength))
        displayName = try reader.read(length: Int(displayNameLength))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(UInt32(truncatingIfNeeded: identifier.bytes.count))
        writer.write(UInt32(truncatingIfNeeded: displayName.bytes.count))
        writer.write(identifier)
        writer.write(displayName)
    }

}
