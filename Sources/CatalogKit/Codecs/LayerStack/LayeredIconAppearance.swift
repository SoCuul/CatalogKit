/// The three appearances a layered icon is authored for.
public enum LayeredIconAppearance: Hashable, Codable, Sendable, CustomStringConvertible {

    case light
    case dark
    case tinted

    public var description: String {
        switch self {
            case .light: return "Light"
            case .dark: return "Dark"
            case .tinted: return "Tinted"
        }
    }


    // MARK: - Lifecycle

    /// Maps a CoreUI appearance name to the appearance IconRendering draws for it.
    ///
    /// `ISAppearanceTintable` is tinted, `NSAppearanceNameDarkAqua` and `UIAppearanceDark` are dark, and any other name is light.
    public init(coreUIAppearanceName name: String?) {
        self = switch name {
            case "ISAppearanceTintable": .tinted
            case "NSAppearanceNameDarkAqua", "UIAppearanceDark": .dark
            default: .light
        }
    }

    init(_ appearance: RenditionKey.Appearance?) {
        self = switch appearance {
            case .dark: .dark
            case .tintable: .tinted
            default: .light
        }
    }

}
