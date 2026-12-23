import Foundation

struct PaddedString: Equatable, Hashable, Sendable {

    var bytes: Data

    var string: String {
        String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
    }


    // MARK: - Lifecycle

    init(bytes: Data) {
        self.bytes = bytes
    }

    init(_ string: String, length: Int) {
        var writer = ByteWriter()
        writer.writeString(string, length: length)

        bytes = writer.data
    }

}
