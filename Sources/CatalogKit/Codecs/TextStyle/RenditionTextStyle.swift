/// A named text style: its font, point sizes, scaling and alignment.
public struct RenditionTextStyle: Hashable, Sendable {

    /// The font's family or PostScript name, or nil for a style the catalog couldn't look up.
    public var fontName: String?

    /// The base point size.
    public var fontSize: Double

    /// The largest point size Dynamic Type scales the style to.
    public var maxPointSize: Double

    /// The smallest point size Dynamic Type scales the style to.
    public var minPointSize: Double

    /// How the style scales with Dynamic Type.
    ///
    /// The format defines no values for it.
    public var scalingStyle: Int64

    /// How the style's text is aligned.
    ///
    /// The format defines no values for it, like ``scalingStyle``.
    public var alignment: Int64

    public init(
        fontName: String? = nil,
        fontSize: Double = 0,
        maxPointSize: Double = 0,
        minPointSize: Double = 0,
        scalingStyle: Int64 = 0,
        alignment: Int64 = 0
    ) {
        self.fontName = fontName
        self.fontSize = fontSize
        self.maxPointSize = maxPointSize
        self.minPointSize = minPointSize
        self.scalingStyle = scalingStyle
        self.alignment = alignment
    }

}
