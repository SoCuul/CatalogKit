/// One row of a catalog's font size table: the point size a theme draws a selector's text at.
public struct ThemeFontSize: Identifiable, Hashable, Sendable {

    /// The selector the size is filed under.
    public var selector: String

    public var pointSize: Float

    public var id: String { selector }


    // MARK: - Lifecycle

    public init(selector: String, pointSize: Float) {
        self.selector = selector
        self.pointSize = pointSize
    }

    init(_ row: ThemeFontSizeTable.Row) {
        self.init(selector: row.key.name.string, pointSize: row.value.pointSize)
    }

}
