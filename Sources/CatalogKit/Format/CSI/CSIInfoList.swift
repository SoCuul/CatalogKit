import Foundation

struct CSIInfoList: BinaryLayout, Equatable, Sendable {

    var chunks: [CSIInfoChunk]

    var trailing: Data


    // MARK: - Lifecycle

    init(chunks: [CSIInfoChunk] = [], trailing: Data = Data()) {
        self.chunks = chunks
        self.trailing = trailing
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        chunks = []

        while reader.remaining >= 8 {
            var attempt = reader
            guard let chunk = try? attempt.read(CSIInfoChunk.self) else { break }

            chunks.append(chunk)
            reader = attempt
        }

        trailing = reader.readRemaining()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(chunks)
        writer.writeBytes(trailing)
    }

}
