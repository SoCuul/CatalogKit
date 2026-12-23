/// One row of a catalog's font table: the font a theme draws a selector's text in.
public struct ThemeFont: Identifiable, Hashable, Sendable {

    /// The selector the font is filed under.
    public var selector: String

    public var postScriptName: String
    public var baselineOffset: Float

    public var id: String { selector }


    // MARK: - Lifecycle

    public init(selector: String, postScriptName: String, baselineOffset: Float = 0) {
        self.selector = selector
        self.postScriptName = postScriptName
        self.baselineOffset = baselineOffset
    }

    init(_ row: ThemeFontTable.Row) {
        self.init(
            selector: row.key.name.string,
            postScriptName: row.value.postScriptName.string,
            baselineOffset: row.value.baselineOffset
        )
    }

}
