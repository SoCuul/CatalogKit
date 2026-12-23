struct FacetRow: BinaryLayout, Equatable, Sendable {

    var hotSpotX: UInt16
    var hotSpotY: UInt16

    var tokens: [KeyToken]


    // MARK: - Lifecycle

    init(hotSpotX: UInt16 = 0, hotSpotY: UInt16 = 0, tokens: [KeyToken]) {
        self.hotSpotX = hotSpotX
        self.hotSpotY = hotSpotY
        self.tokens = tokens
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        hotSpotX = try reader.read()
        hotSpotY = try reader.read()

        let count: UInt16 = try reader.read()
        tokens = try reader.readArray(count: Int(count))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(hotSpotX)
        writer.write(hotSpotY)
        writer.write(UInt16(truncatingIfNeeded: tokens.count))
        writer.write(tokens)
    }

}
