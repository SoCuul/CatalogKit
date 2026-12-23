import Foundation

struct RenditionTable: Equatable, Sendable {

    struct Row: Equatable, Sendable {

        var key: KeyTokens
        var record: CSIRecord

        init(key: KeyTokens, record: CSIRecord) {
            self.key = key
            self.record = record
        }

    }


    // MARK: -

    private static let bigEndianTags = [Data("CTSI".utf8), Data("PKSI".utf8)]

    var rows: [Row]


    // MARK: - Lifecycle

    init(rows: [Row] = []) {
        self.rows = rows
    }

    init(
        _ tree: BOMTree,
        byteOrder: ByteOrder = .little,
        progress: ((_ completed: Int, _ total: Int) -> Void)? = nil
    ) throws(FormatError) {
        var rows: [Row] = []
        for (index, entry) in tree.entries.enumerated() {
            if index.isMultiple(of: Catalog.progressInterval) { progress?(index, tree.entries.count) }

            rows.append(Row(
                key: try KeyTokens(bytes: entry.key, byteOrder: byteOrder),
                record: try CSIRecord(bytes: entry.value, byteOrder: Self.byteOrder(ofRecord: entry.value))
            ))
        }

        self.rows = rows
    }


    // MARK: - Records

    static func byteOrder(ofRecord bytes: Data) -> ByteOrder {
        bigEndianTags.contains(bytes.prefix(4)) ? .big : .little
    }

}
