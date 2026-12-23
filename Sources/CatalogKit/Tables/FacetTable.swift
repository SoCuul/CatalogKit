import Foundation

struct FacetTable: Equatable, Sendable {

    struct Row: Equatable, Sendable {

        var key: Data
        var value: FacetRow

        var name: String { String(decoding: key, as: UTF8.self) }

        init(key: Data, value: FacetRow) {
            self.key = key
            self.value = value
        }

        init(name: String, value: FacetRow) {
            self.init(key: Data(name.utf8), value: value)
        }

    }


    // MARK: -

    var rows: [Row]


    // MARK: - Lifecycle

    init(rows: [Row] = []) {
        self.rows = rows
    }

    init(_ tree: BOMTree, byteOrder: ByteOrder = .little) throws(FormatError) {
        var rows: [Row] = []
        for entry in tree.entries {
            rows.append(Row(key: entry.key, value: try FacetRow(bytes: entry.value, byteOrder: byteOrder)))
        }

        self.rows = rows
    }

    subscript(name: String) -> FacetRow? {
        let key = Data(name.utf8)

        return rows.first { $0.key == key }?.value
    }

}
