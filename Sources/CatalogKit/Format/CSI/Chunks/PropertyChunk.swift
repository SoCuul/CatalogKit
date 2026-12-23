import Foundation

struct PropertyChunk: BinaryLayout, Equatable, Sendable {

    var reserved: UInt32

    // `0` a string, `1` a 64-bit integer, `2` a double, `3` four doubles of a color
    var valueType: UInt32

    // Only a color uses it, and only the low four bits
    var colorSpace: UInt32

    // Padded past its terminator with bytes that mean nothing
    var key: PaddedString
    var value: Data


    // MARK: - Lifecycle

    init(reserved: UInt32 = 0, valueType: UInt32, colorSpace: UInt32 = 0, key: PaddedString, value: Data) {
        self.reserved = reserved
        self.valueType = valueType
        self.colorSpace = colorSpace
        self.key = key
        self.value = value
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        reserved = try reader.read()

        let keyLength: UInt32 = try reader.read()
        let valueLength: UInt32 = try reader.read()
        valueType = try reader.read()
        colorSpace = try reader.read()
        key = try reader.read(length: Int(keyLength))
        value = try reader.readBytes(Int(valueLength))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(reserved)
        writer.write(UInt32(truncatingIfNeeded: key.bytes.count))
        writer.write(UInt32(truncatingIfNeeded: value.count))
        writer.write(valueType)
        writer.write(colorSpace)
        writer.write(key)
        writer.writeBytes(value)
    }

}
