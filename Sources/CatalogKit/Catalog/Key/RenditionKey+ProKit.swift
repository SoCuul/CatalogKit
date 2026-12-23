extension RenditionKey {

    /// The ProKit look (color scheme) a rendition is drawn for.
    public enum Look: UInt16, AttributeEnum {
        case `default` = 0
        case classic = 1
        case dark = 2
        case gray = 3
        case charcoal = 4
        case night = 5
        case luna = 7
        case custom = 1001

        public var description: String {
            switch self {
                case .default: return "Default"
                case .classic: return "Classic"
                case .dark: return "Dark"
                case .gray: return "Gray"
                case .charcoal: return "Charcoal"
                case .night: return "Night"
                case .luna: return "Luna"
                case .custom: return "Custom"
            }
        }
    }

    /// A ProKit key's state, which names 3, 5 and 6 differently from ``State``.
    public enum ProKitState: UInt16, AttributeEnum {
        case normal = 0
        case rollover = 1
        case pressed = 2
        case inactive = 3
        case disabled = 4
        case emphasized = 5
        case highlight = 6

        public var description: String {
            switch self {
                case .normal: return "Normal"
                case .rollover: return "Rollover"
                case .pressed: return "Pressed"
                case .inactive: return "Inactive"
                case .disabled: return "Disabled"
                case .emphasized: return "Emphasized"
                case .highlight: return "Highlight"
            }
        }
    }

    /// ProKit's variant of an element, such as a bezel style.
    public enum Variant: UInt16, AttributeEnum {
        case normal = 0
        case hud = 1
        case inset = 2
        case darkInset = 3
        case matte = 4
        case revealed = 5

        public var description: String {
            switch self {
                case .normal: return "Normal"
                case .hud: return "HUD"
                case .inset: return "Inset"
                case .darkInset: return "Dark Inset"
                case .matte: return "Matte"
                case .revealed: return "Revealed"
            }
        }
    }


    // MARK: -

    /// Whether this key belongs to a ProKit catalog, whose elements and parts are the catalog's own numbering.
    ///
    /// ProKit files every rendition under a concrete look, never the default.
    public var isProKit: Bool { self[.look] != 0 }

    /// The look as a ``Look``, or nil for a value it doesn't name.
    public var look: Look? { Look(rawValue: self[.look]) }

    /// The state as a ``ProKitState``, or nil for a value it doesn't name.
    public var proKitState: ProKitState? { ProKitState(rawValue: self[.state]) }

    /// The variant as a ``Variant``, or nil for a value it doesn't name.
    public var proKitVariant: Variant? { Variant(rawValue: self[.variant]) }

}
