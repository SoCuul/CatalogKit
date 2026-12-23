import Foundation

struct ThemeColorTable: Equatable, Sendable {

    enum Value: Equatable, Sendable {

        case definition(ColorRow)

        case bare(BGRA)

        var color: BGRA {
            switch self {
                case .definition(let row): return row.color
                case .bare(let color): return color
            }
        }

    }

    struct Row: Equatable, Sendable {

        var key: ColorKey
        var value: Value

        init(key: ColorKey, value: Value) {
            self.key = key
            self.value = value
        }

    }


    // MARK: -

    private static let bareLength = 4

    var rows: [Row]


    // MARK: - Lifecycle

    init(rows: [Row] = []) {
        self.rows = rows
    }

    init(_ tree: BOMTree, byteOrder: ByteOrder = .little) throws(FormatError) {
        var rows: [Row] = []
        for entry in tree.entries {
            let value: Value = entry.value.count == Self.bareLength
                ? .bare(try BGRA(bytes: entry.value, byteOrder: byteOrder))
                : .definition(try ColorRow(bytes: entry.value, byteOrder: byteOrder))

            rows.append(Row(key: try ColorKey(bytes: entry.key, byteOrder: byteOrder), value: value))
        }

        self.rows = rows
    }

    subscript(name: String, look look: UInt32 = 0) -> Row? {
        rows.first { $0.key.look == look && $0.key.name.string == name }
    }

}
