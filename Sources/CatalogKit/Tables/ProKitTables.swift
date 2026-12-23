import Foundation

struct ProKitTables: Equatable, Sendable {

    struct NameRow: Equatable, Sendable {

        var number: UInt32
        var value: ProKitNameRow

        init(number: UInt32, value: ProKitNameRow) {
            self.number = number
            self.value = value
        }

    }

    struct ZeroCodeRow: Equatable, Sendable {

        var number: UInt16
        var value: ProKitZeroCodeRow

        init(number: UInt16, value: ProKitZeroCodeRow) {
            self.number = number
            self.value = value
        }

    }


    // MARK: -

    var elements: [NameRow]
    var parts: [NameRow]
    var glyphs: [ZeroCodeRow]
    var bezels: [ZeroCodeRow]


    // MARK: - Lifecycle

    init(
        elements: [NameRow] = [],
        parts: [NameRow] = [],
        glyphs: [ZeroCodeRow] = [],
        bezels: [ZeroCodeRow] = []
    ) {
        self.elements = elements
        self.parts = parts
        self.glyphs = glyphs
        self.bezels = bezels
    }


    // MARK: - Rows

    static func nameRows(_ tree: BOMTree, byteOrder: ByteOrder) throws(FormatError) -> [NameRow] {
        var rows: [NameRow] = []
        for entry in tree.entries {
            var key = ByteReader(entry.key, byteOrder: byteOrder)
            rows.append(NameRow(
                number: try key.read(),
                value: try ProKitNameRow(bytes: entry.value, byteOrder: byteOrder)
            ))
        }

        return rows
    }

    static func zeroCodeRows(_ tree: BOMTree, byteOrder: ByteOrder) throws(FormatError) -> [ZeroCodeRow] {
        var rows: [ZeroCodeRow] = []
        for entry in tree.entries {
            var key = ByteReader(entry.key, byteOrder: byteOrder)
            rows.append(ZeroCodeRow(
                number: try key.read(),
                value: try ProKitZeroCodeRow(bytes: entry.value, byteOrder: byteOrder)
            ))
        }

        return rows
    }

}
