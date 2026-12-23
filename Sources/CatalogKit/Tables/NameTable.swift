import Foundation

struct NameTable: Equatable, Sendable {

    struct Row: Equatable, Sendable {

        var key: Data
        var value: NameIdentifierRow

        var name: String { String(decoding: key, as: UTF8.self) }

        init(key: Data, value: NameIdentifierRow) {
            self.key = key
            self.value = value
        }

        init(name: String, identifier: UInt16) {
            self.init(key: Data(name.utf8), value: NameIdentifierRow(identifier: identifier))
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
            rows.append(Row(key: entry.key, value: try NameIdentifierRow(bytes: entry.value, byteOrder: byteOrder)))
        }

        self.rows = rows
    }


    // MARK: - Lookup

    func identifier(forName name: String) -> UInt16? {
        let key = Data(name.utf8)

        return rows.first { $0.key == key }?.value.identifier
    }

    func name(forIdentifier identifier: UInt16) -> String? {
        rows.first { $0.value.identifier == identifier }?.name
    }

}
