import Foundation

extension BinaryLayout {

    init(bytes: Data, byteOrder: ByteOrder = .little) throws(FormatError) {
        var reader = ByteReader(bytes, byteOrder: byteOrder)
        self = try reader.read(Self.self)

        guard reader.isAtEnd else {
            var error = reader.invalid("\(reader.remaining) bytes left over")
            error.structure = "\(Self.self)"
            throw error
        }
    }

    func bytes(byteOrder: ByteOrder = .little) -> Data {
        var writer = ByteWriter(byteOrder: byteOrder)
        writer.write(self)

        return writer.data
    }

}
