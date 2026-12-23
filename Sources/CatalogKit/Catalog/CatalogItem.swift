/// Anything a catalog lists: a rendition, or a row of one of its theme tables.
public enum CatalogItem: Identifiable, Hashable, Sendable {

    case rendition(Rendition)
    case themeColor(ThemeColor)
    case themeFont(ThemeFont)
    case themeFontSize(ThemeFontSize)

    /// What an item is filed under, unique across every sort of item in one catalog.
    public enum ID: Hashable, Sendable, Codable {
        case rendition(RenditionKey)
        case themeColor(ThemeColor.ID)
        case themeFont(selector: String)
        case themeFontSize(selector: String)

        /// The rendition's key, or nil for a row of a theme table.
        public var renditionKey: RenditionKey? {
            if case .rendition(let key) = self { return key }
            return nil
        }
    }

    /// The kind of rendition an item is, or the theme table it comes from.
    ///
    /// A theme color is its own kind, apart from the ``Rendition/Kind/color`` a color set compiles to.
    public enum Kind: Hashable, Sendable, CaseIterable, CustomStringConvertible {
        case rendition(Rendition.Kind)
        case themeColor
        case themeFont
        case themeFontSize

        /// Every rendition kind in its own order, followed by the theme tables.
        public static var allCases: [Kind] {
            Rendition.Kind.allCases.map(Kind.rendition) + [.themeColor, .themeFont, .themeFontSize]
        }

        public var description: String {
            switch self {
                case .rendition(let kind): return kind.description
                case .themeColor: return "Theme Color"
                case .themeFont: return "Theme Font"
                case .themeFontSize: return "Theme Font Size"
            }
        }
    }


    // MARK: -

    public var id: ID {
        switch self {
            case .rendition(let rendition): return .rendition(rendition.key)
            case .themeColor(let color): return .themeColor(color.id)
            case .themeFont(let font): return .themeFont(selector: font.selector)
            case .themeFontSize(let size): return .themeFontSize(selector: size.selector)
        }
    }

    public var kind: Kind {
        switch self {
            case .rendition(let rendition): return .rendition(rendition.kind)
            case .themeColor: return .themeColor
            case .themeFont: return .themeFont
            case .themeFontSize: return .themeFontSize
        }
    }

    /// The rendition, or nil for a row of a theme table.
    public var rendition: Rendition? {
        if case .rendition(let rendition) = self { return rendition }
        return nil
    }

    /// The name as a user reads it. See ``Rendition/displayName``.
    public var displayName: String {
        rendition?.displayName ?? name
    }

    public var name: String {
        switch self {
            case .rendition(let rendition): return rendition.name
            case .themeColor(let color): return color.name
            case .themeFont(let font): return font.selector
            case .themeFontSize(let size): return size.selector
        }
    }

}
