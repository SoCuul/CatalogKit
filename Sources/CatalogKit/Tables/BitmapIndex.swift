import Foundation

struct BitmapIndex: Equatable, Sendable {

    struct Row: Equatable, Sendable {

        var identifier: UInt32
        var value: BitmapIndexRow

        init(identifier: UInt32, value: BitmapIndexRow) {
            self.identifier = identifier
            self.value = value
        }

    }


    // MARK: -

    var rows: [Row]


    // MARK: - Lifecycle

    init(_ tree: BOMTree, byteOrder: ByteOrder = .little) throws(FormatError) {
        var rows: [Row] = []
        for entry in tree.entries {
            var key = ByteReader(entry.key, byteOrder: .big)
            rows.append(Row(
                identifier: try key.read(),
                value: try BitmapIndexRow(bytes: entry.value, byteOrder: byteOrder)
            ))
        }

        self.rows = rows
    }

}
