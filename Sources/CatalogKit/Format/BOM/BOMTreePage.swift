import Foundation

struct BOMTreePage: BinaryLayout, Equatable, Sendable {

    struct Entry: BinaryLayout, Equatable, Sendable {

        var block: UInt32

        var keyBlock: UInt32

        init(block: UInt32, keyBlock: UInt32) {
            self.block = block
            self.keyBlock = keyBlock
        }

        init(from reader: inout ByteReader) throws(FormatError) {
            block = try reader.read()
            keyBlock = try reader.read()
        }

        func write(to writer: inout ByteWriter) {
            writer.write(block)
            writer.write(keyBlock)
        }

    }


    // MARK: -

    var isLeaf: UInt16

    var forward: UInt32
    var backward: UInt32
    var entries: [Entry]

    var lastChild: UInt32?

    var trailing: Data


    // MARK: - Lifecycle

    init(
        isLeaf: UInt16 = 1,
        forward: UInt32 = 0,
        backward: UInt32 = 0,
        entries: [Entry],
        lastChild: UInt32? = 0,
        trailing: Data = Data()
    ) {
        self.isLeaf = isLeaf
        self.forward = forward
        self.backward = backward
        self.entries = entries
        self.lastChild = lastChild
        self.trailing = trailing
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        isLeaf = try reader.read()

        let count: UInt16 = try reader.read()
        forward = try reader.read()
        backward = try reader.read()
        entries = try reader.readArray(count: Int(count))
        lastChild = isLeaf == 0 || reader.remaining >= 4 ? try reader.read() : nil
        trailing = reader.readRemaining()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(isLeaf)
        writer.write(UInt16(truncatingIfNeeded: entries.count))
        writer.write(forward)
        writer.write(backward)
        writer.write(entries)
        if let lastChild { writer.write(lastChild) }
        writer.writeBytes(trailing)
    }


    // MARK: - Inline keys

    func inlineKeys(ofSize keySize: Int) -> [Data]? {
        guard keySize > 0, trailing.count / keySize >= entries.count else { return nil }

        return entries.indices.map { index in
            let start = trailing.startIndex + index * keySize
            return trailing[start ..< start + keySize]
        }
    }

}
