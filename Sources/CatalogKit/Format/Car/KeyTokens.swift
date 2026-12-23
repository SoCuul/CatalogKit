struct KeyTokens: BinaryLayout, Equatable, Hashable, Sendable {

    var values: [UInt16]


    // MARK: - Lifecycle

    init(values: [UInt16]) {
        self.values = values
    }

    init(_ tokens: [KeyToken], in format: KeyFormat) throws(FormatError) {
        var values = [UInt16](repeating: 0, count: format.attributes.count)

        for token in tokens {
            guard let slot = format.attributes.firstIndex(of: UInt32(token.attribute)) else {
                throw FormatError(
                    structure: "KeyTokens",
                    offset: 0,
                    reason: .invalid("The key format has no slot for attribute \(token.attribute)")
                )
            }

            values[slot] = token.value
        }

        self.values = values
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        values = try reader.readArray(count: reader.remaining / 2)

        guard reader.isAtEnd else {
            throw reader.invalid("\(reader.remaining) bytes past the last whole slot")
        }
    }

    func write(to writer: inout ByteWriter) {
        writer.write(values)
    }


    // MARK: - Tokens

    func tokens(in format: KeyFormat) throws(FormatError) -> [KeyToken] {
        guard values.count == format.attributes.count else {
            throw FormatError(
                structure: "KeyTokens",
                offset: 0,
                reason: .invalid("\(values.count) slots against a key format of \(format.attributes.count)")
            )
        }

        var tokens: [KeyToken] = []
        for (attribute, value) in zip(format.attributes, values) {
            guard let attribute = UInt16(exactly: attribute) else {
                throw FormatError(
                    structure: "KeyTokens",
                    offset: 0,
                    reason: .invalid("Attribute \(attribute) doesn't fit a key token")
                )
            }

            tokens.append(KeyToken(attribute: attribute, value: value))
        }

        return tokens
    }

}
