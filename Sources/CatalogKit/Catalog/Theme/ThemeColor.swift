/// One row of a catalog's own color table, which a theme looks up by name.
///
/// Not a rendition: it has no key and no record.
public struct ThemeColor: Identifiable, Hashable, Sendable {

    /// What a theme color is filed under.
    public struct ID: Hashable, Sendable, Codable {

        public var name: String

        /// The look as stored, zero in anything but a ProKit catalog, which files a color once per look.
        public var look: UInt32

        /// The ProKit look the color is filed under, or nil for a value with no known look.
        public var namedLook: RenditionKey.Look? { RenditionKey.Look(rawValue: UInt16(truncatingIfNeeded: look)) }

        public init(name: String, look: UInt32 = 0) {
            self.name = name
            self.look = look
        }
    }


    // MARK: -

    public var id: ID

    public var red: UInt8
    public var green: UInt8
    public var blue: UInt8
    public var alpha: UInt8

    /// Whether the color is excluded from the contrast filter ProKit draws its looks with.
    ///
    /// A ProKit catalog's own rows have no room for it.
    public var isExcludedFromContrastFilter: Bool

    public var name: String { id.name }


    // MARK: - Lifecycle

    public init(
        id: ID,
        red: UInt8,
        green: UInt8,
        blue: UInt8,
        alpha: UInt8,
        isExcludedFromContrastFilter: Bool = false
    ) {
        self.id = id
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
        self.isExcludedFromContrastFilter = isExcludedFromContrastFilter
    }

    init(_ row: ThemeColorTable.Row) {
        let color = row.value.color
        var isExcluded = false
        if case .definition(let definition) = row.value {
            isExcluded = definition.flags & 1 != 0
        }

        self.init(
            id: ID(name: row.key.name.string, look: row.key.look),
            red: color.red,
            green: color.green,
            blue: color.blue,
            alpha: color.alpha,
            isExcludedFromContrastFilter: isExcluded
        )
    }

}


extension KeyedList where Key == ThemeColor.ID {

    /// Accesses the color named `name` under look zero, which is every color outside a ProKit catalog.
    public subscript(name: String) -> Element? {
        self[ThemeColor.ID(name: name)]
    }

}
