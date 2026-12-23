struct ThemeFontSizeTable: Equatable, Sendable {

    struct Row: Equatable, Sendable {

        var key: SelectorKey
        var value: FontSizeRow

        init(key: SelectorKey, value: FontSizeRow) {
            self.key = key
            self.value = value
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
            rows.append(Row(
                key: try SelectorKey(bytes: entry.key, byteOrder: byteOrder),
                value: try FontSizeRow(bytes: entry.value, byteOrder: byteOrder)
            ))
        }

        self.rows = rows
    }

    subscript(selector: String) -> FontSizeRow? {
        rows.first { $0.key.name.string == selector }?.value
    }

}
