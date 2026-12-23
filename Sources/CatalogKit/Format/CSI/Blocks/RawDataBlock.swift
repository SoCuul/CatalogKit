import Foundation

struct RawDataBlock: BinaryLayout, Equatable, Sendable {

    static let tag = "RAWD".fourCC

    var tag: UInt32

    var compressed: UInt32
    var data: Data


    // MARK: - Lifecycle

    init(tag: UInt32 = RawDataBlock.tag, compressed: UInt32 = 0, data: Data) {
        self.tag = tag
        self.compressed = compressed
        self.data = data
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        compressed = try reader.read()

        let length: UInt32 = try reader.read()
        data = try reader.readBytes(Int(length))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(compressed)
        writer.write(UInt32(truncatingIfNeeded: data.count))
        writer.writeBytes(data)
    }

}
