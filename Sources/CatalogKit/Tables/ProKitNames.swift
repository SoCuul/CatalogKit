/// What a ProKit catalog calls the elements and parts it numbers for itself, and which of them its artwork-only glyphs and bezels draw.
public struct ProKitNames: Equatable, Sendable {

    /// The two names an element or part is filed under.
    public struct Name: Equatable, Sendable {

        /// The constant source code uses, such as `kProThemePushButtonID`.
        public var constant: String

        /// The readable name, such as `Push Button`.
        public var display: String

        public init(constant: String, display: String) {
            self.constant = constant
            self.display = display
        }
    }

    /// The element and part an artwork-only glyph or bezel draws.
    public struct ZeroCodeEntry: Equatable, Sendable {
        public var element: UInt16
        public var part: UInt16

        public init(element: UInt16, part: UInt16) {
            self.element = element
            self.part = part
        }
    }


    // MARK: -

    /// Element numbers to their names.
    public var elements: [UInt16: Name]

    /// Part numbers to their names.
    public var parts: [UInt16: Name]

    /// Each artwork-only glyph's number to the element and part it draws.
    public var zeroCodeGlyphs: [UInt16: ZeroCodeEntry]

    /// Each artwork-only bezel's number to the element and part it draws.
    public var zeroCodeBezels: [UInt16: ZeroCodeEntry]


    // MARK: - Lifecycle

    public init(
        elements: [UInt16: Name] = [:],
        parts: [UInt16: Name] = [:],
        zeroCodeGlyphs: [UInt16: ZeroCodeEntry] = [:],
        zeroCodeBezels: [UInt16: ZeroCodeEntry] = [:]
    ) {
        self.elements = elements
        self.parts = parts
        self.zeroCodeGlyphs = zeroCodeGlyphs
        self.zeroCodeBezels = zeroCodeBezels
    }

    init(_ tables: ProKitTables) {
        self.init(
            elements: Self.names(tables.elements),
            parts: Self.names(tables.parts),
            zeroCodeGlyphs: Self.entries(tables.glyphs),
            zeroCodeBezels: Self.entries(tables.bezels)
        )
    }

    private static func names(_ rows: [ProKitTables.NameRow]) -> [UInt16: Name] {
        var names: [UInt16: Name] = [:]
        for row in rows {
            guard let number = UInt16(exactly: row.number), names[number] == nil else { continue }

            names[number] = Name(constant: row.value.identifier.string, display: row.value.displayName.string)
        }

        return names
    }

    private static func entries(_ rows: [ProKitTables.ZeroCodeRow]) -> [UInt16: ZeroCodeEntry] {
        var entries: [UInt16: ZeroCodeEntry] = [:]
        for row in rows {
            guard let element = UInt16(exactly: row.value.element),
                  let part = UInt16(exactly: row.value.part),
                  entries[row.number] == nil
                    else { continue }

            entries[row.number] = ZeroCodeEntry(element: element, part: part)
        }

        return entries
    }

}
