struct BGRA: BinaryLayout, Equatable, Sendable {

    var blue: UInt8
    var green: UInt8
    var red: UInt8
    var alpha: UInt8


    // MARK: - Lifecycle

    init(blue: UInt8, green: UInt8, red: UInt8, alpha: UInt8) {
        self.blue = blue
        self.green = green
        self.red = red
        self.alpha = alpha
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        let word: UInt32 = try reader.read()

        blue = UInt8(truncatingIfNeeded: word)
        green = UInt8(truncatingIfNeeded: word >> 8)
        red = UInt8(truncatingIfNeeded: word >> 16)
        alpha = UInt8(truncatingIfNeeded: word >> 24)
    }

    func write(to writer: inout ByteWriter) {
        writer.write(UInt32(blue) | UInt32(green) << 8 | UInt32(red) << 16 | UInt32(alpha) << 24)
    }

}
