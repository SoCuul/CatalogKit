extension RenditionKey {

    /// The scale factor an image was authored for.
    public enum Scale: UInt16, AttributeEnum {
        case universal = 0
        case one = 1
        case two = 2
        case three = 3

        public var description: String {
            switch self {
                case .universal: return "Universal"
                case .one: return "1x"
                case .two: return "2x"
                case .three: return "3x"
            }
        }

        /// The description prefixed with `@`, as in a filename suffix: `@ 2x`.
        public var formattedDescription: String {
            "@ " + description
        }
    }

    /// The idiom (platform target) a rendition is intended for.
    public enum Idiom: AttributeEnum, Codable, Sendable {
        /// All platforms.
        case universal
        case iphone
        case ipad
        case tv
        case watch
        case vision
        case home
        case carPlay
        /// A native Mac rendition, as opposed to ``macCatalyst``.
        case mac
        case macCatalyst
        /// App Store artwork.
        case marketing

        /// The subtype marking a rendition as Mac Catalyst, whose idiom otherwise reads as `ipad`.
        public static let macCatalystSubtype: UInt16 = 32401

        /// Reads the pair a key stores, since Mac Catalyst is the iPad idiom with a subtype.
        ///
        /// Nil for an unrecognized idiom.
        public init?(rawIdiom: UInt16, rawSubtype: UInt16) {
            if rawSubtype == Self.macCatalystSubtype {
                self = .macCatalyst
                return
            }

            switch rawIdiom {
                case 0: self = .universal
                case 1: self = .iphone
                case 2: self = .ipad
                case 3: self = .tv
                case 4: self = .carPlay
                case 5: self = .watch
                case 6: self = .marketing
                case 7: self = .mac
                case 8: self = .vision
                case 9: self = .home
                default: return nil
            }
        }

        public var description: String {
            switch self {
                case .universal: return "Universal"
                case .iphone: return "iPhone"
                case .ipad: return "iPad"
                case .tv: return "Apple TV"
                case .watch: return "Apple Watch"
                case .vision: return "Apple Vision"
                case .home: return "Home"
                case .carPlay: return "CarPlay"
                case .mac: return "Mac"
                case .macCatalyst: return "Mac Catalyst"
                case .marketing: return "Marketing"
            }
        }
    }

    /// The display gamut a rendition is restricted to, if any.
    ///
    /// Only an image with a separate wide-gamut bitmap sets it.
    /// A color keeps its color space on its `CGColor` instead.
    /// CoreUI names ``any`` `kCoreThemeDisplayGamutSRGB`, but on a key it means no restriction.
    public enum DisplayGamut: UInt16, AttributeEnum {
        case any = 0
        case p3 = 1
        case rec2020 = 2

        public var description: String {
            switch self {
                case .any: return "Universal"
                case .p3: return "Display P3"
                case .rec2020: return "Rec. 2020"
            }
        }
    }

    /// The appearance (light/dark/high-contrast) a rendition was authored for.
    ///
    /// Unlike other typed attributes it's keyed by name: a catalog numbers its own appearances,
    /// so one number means different ones in different files. See ``init(identifier:name:)``.
    public enum Appearance: Hashable, Sendable, AttributeEnum {
        case any
        case light
        case dark
        case vibrantLight
        case vibrantDark
        case highContrastAny
        case highContrastLight
        case highContrastDark
        case highContrastVibrantLight
        case highContrastVibrantDark
        case tintable
        /// An unrecognized name, carried verbatim.
        case other(String)

        /// The appearance a key's identifier stands for, given the name its catalog files it under.
        ///
        /// Nil when the catalog doesn't name it, so show the number instead.
        /// Identifier 0 is exempt: it means "any appearance", and files often leave it out of the table.
        public init?(identifier: UInt16, name: String?) {
            guard let name else {
                guard identifier == 0 else { return nil }
                self = .any
                return
            }
            self.init(name: name)
        }

        /// Maps AppKit's, UIKit's and CoreUI's spellings of the same appearance onto one case.
        public init(name: String) {
            var text = name
            for prefix in ["NSAppearanceName", "UIAppearance", "ISAppearance"]
            where text.hasPrefix(prefix) {
                text = String(text.dropFirst(prefix.count))
            }
            self = switch text {
                case "Any", "System": .any
                case "Light", "Aqua": .light
                case "Dark", "DarkAqua": .dark
                case "VibrantLight": .vibrantLight
                case "VibrantDark": .vibrantDark
                case "HighContrastAny", "AccessibilitySystem": .highContrastAny
                case "HighContrastLight", "AccessibilityAqua": .highContrastLight
                case "HighContrastDark", "AccessibilityDarkAqua": .highContrastDark
                case "AccessibilityVibrantLight": .highContrastVibrantLight
                case "AccessibilityVibrantDark": .highContrastVibrantDark
                case "Tintable": .tintable
                default: .other(name)
            }
        }

        /// Every named appearance, leaving out ``other(_:)``.
        public static var allCases: [Appearance] {
            [
                .any,
                .light,
                .dark,
                .vibrantLight,
                .vibrantDark,
                .highContrastAny,
                .highContrastLight,
                .highContrastDark,
                .highContrastVibrantLight,
                .highContrastVibrantDark,
                .tintable,
            ]
        }

        public var description: String {
            switch self {
                case .any: return "Any"
                case .light: return "Light"
                case .dark: return "Dark"
                case .vibrantLight: return "Vibrant Light"
                case .vibrantDark: return "Vibrant Dark"
                case .highContrastAny: return "High Contrast Any"
                case .highContrastLight: return "High Contrast Light"
                case .highContrastDark: return "High Contrast Dark"
                case .highContrastVibrantLight: return "High Contrast Vibrant Light"
                case .highContrastVibrantDark: return "High Contrast Vibrant Dark"
                case .tintable: return "Tintable"
                case .other(let name): return name
            }
        }
    }

    /// An SF Symbol's weight, CoreUI's `kCoreThemeGlyphWeight*` ordinals.
    ///
    /// Zero on a key means the rendition isn't a symbol.
    public enum GlyphWeight: UInt16, AttributeEnum {
        case ultralight = 1
        case thin = 2
        case light = 3
        case regular = 4
        case medium = 5
        case semibold = 6
        case bold = 7
        case heavy = 8
        case black = 9

        public var description: String {
            switch self {
                case .ultralight: return "Ultralight"
                case .thin: return "Thin"
                case .light: return "Light"
                case .regular: return "Regular"
                case .medium: return "Medium"
                case .semibold: return "Semibold"
                case .bold: return "Bold"
                case .heavy: return "Heavy"
                case .black: return "Black"
            }
        }
    }

    /// An SF Symbol's size, CoreUI's `kCoreThemeGlyphSize*` ordinals.
    ///
    /// Zero on a key means the rendition isn't a symbol.
    public enum GlyphSize: UInt16, AttributeEnum {
        case small = 1
        case medium = 2
        case large = 3

        public var description: String {
            switch self {
                case .small: return "Small"
                case .medium: return "Medium"
                case .large: return "Large"
            }
        }
    }

    /// The Metal GPU family a rendition requires.
    ///
    /// CoreUI's `kCoreThemeFeatureSetMetalGPUFamily*` ordinals,
    /// which are offset by one from the family number because slot 3 holds a deprecated first take on Apple 3.
    public enum GraphicsClass: UInt16, AttributeEnum {
        case openGLES2 = 0
        case apple1 = 1
        case apple2 = 2
        /// Superseded by ``apple3``, kept so historical keys round-trip.
        case apple3v1 = 3
        case apple3 = 4
        case apple4 = 5
        case apple5 = 6
        case apple6 = 7
        case apple7 = 8
        case apple8 = 9
        case apple9 = 10
        case apple10 = 11
        case apple11 = 12

        public var description: String {
            switch self {
                case .openGLES2: return "OpenGL ES 2"
                case .apple1: return "Apple 1 (Metal 1v2)"
                case .apple2: return "Apple 2 (Metal 2v2)"
                case .apple3v1: return "Apple 3 (Metal 3v1)"
                case .apple3: return "Apple 3 (Metal 3v2)"
                case .apple4: return "Apple 4 (Metal 4v1)"
                case .apple5: return "Apple 5 (Metal 5v1)"
                case .apple6: return "Apple 6"
                case .apple7: return "Apple 7"
                case .apple8: return "Apple 8"
                case .apple9: return "Apple 9"
                case .apple10: return "Apple 10"
                case .apple11: return "Apple 11"
            }
        }
    }

    /// The minimum device memory a rendition requires.
    ///
    /// CoreUI's `kCoreThemeMemoryClass*` ordinals, which aren't in GB order.
    public enum MemoryClass: UInt16, AttributeEnum {
        /// CoreUI's `kCoreThemeMemoryClassLow`.
        ///
        /// Also the value a key carries when it states no memory requirement, so ``RenditionKey/Attribute/memoryClass`` hides it.
        case low = 0
        case gb1 = 1
        case gb1_5 = 15
        case gb2 = 2
        case gb3 = 4
        case gb4 = 3
        case gb6 = 6
        case gb8 = 8
        case gb9 = 9
        case gb12 = 12
        case gb16 = 16

        public var description: String {
            switch self {
                case .low: return "512 MB"
                case .gb1: return "1 GB"
                case .gb1_5: return "1.5 GB"
                case .gb2: return "2 GB"
                case .gb3: return "3 GB"
                case .gb4: return "4 GB"
                case .gb6: return "6 GB"
                case .gb8: return "8 GB"
                case .gb9: return "9 GB"
                case .gb12: return "12 GB"
                case .gb16: return "16 GB"
            }
        }
    }

    /// The OS generation a rendition is gated to.
    ///
    /// CoreUI's `kCoreThemeDeploymentTarget*` ordinals, in the order they were added, so each "plus" target sits right after its year.
    public enum DeploymentTarget: UInt16, AttributeEnum {
        case any = 0
        case year2016 = 1
        case year2017 = 2
        case year2018 = 3
        case year2018Plus = 4
        case year2019 = 5
        case year2020 = 6
        case year2021 = 7
        case year2022 = 8
        case year2023 = 9
        case year2023Plus = 10
        case year2024 = 11
        case year2025 = 12
        case year2026 = 13
        case year2027 = 14

        public var description: String {
            switch self {
                case .any: return "Any"
                case .year2016: return "2016"
                case .year2017: return "2017"
                case .year2018: return "2018"
                case .year2018Plus: return "2018+"
                case .year2019: return "2019"
                case .year2020: return "2020"
                case .year2021: return "2021"
                case .year2022: return "2022"
                case .year2023: return "2023"
                case .year2023Plus: return "2023+"
                case .year2024: return "2024"
                case .year2025: return "2025"
                case .year2026: return "2026"
                case .year2027: return "2027"
            }
        }
    }

    /// Which layer of a stacked UI element a rendition contributes.
    public enum Layer: UInt16, AttributeEnum {
        case base = 0
        case highlight = 1
        case mask = 2
        case pulse = 3
        case hitMask = 4
        case patternOverlay = 5
        case outline = 6
        case interior = 7

        public var description: String {
            switch self {
                case .base: return "Base"
                case .highlight: return "Highlight"
                case .mask: return "Mask"
                case .pulse: return "Pulse"
                case .hitMask: return "Hit Mask"
                case .patternOverlay: return "Pattern Overlay"
                case .outline: return "Outline"
                case .interior: return "Interior"
            }
        }
    }

    /// A horizontal or vertical size class the rendition targets.
    public enum SizeClass: UInt16, AttributeEnum {
        case unspecified = 0
        case compact = 1
        case regular = 2

        public var description: String {
            switch self {
                case .unspecified: return "Unspecified"
                case .compact: return "Compact"
                case .regular: return "Regular"
            }
        }
    }

    /// The control size a rendition is drawn at (e.g. regular vs mini controls).
    public enum Size: UInt16, AttributeEnum {
        case regular = 0
        case small = 1
        case mini = 2
        case large = 3

        public var description: String {
            switch self {
                case .regular: return "Regular"
                case .small: return "Small"
                case .mini: return "Mini"
                case .large: return "Large"
            }
        }
    }

    /// The on/off/mixed value state a rendition represents (e.g. a checkbox).
    public enum Value: UInt16, AttributeEnum {
        case off = 0
        case on = 1
        case mixed = 2

        public var description: String {
            switch self {
                case .off: return "Off"
                case .on: return "On"
                case .mixed: return "Mixed"
            }
        }
    }

    /// The orientation a rendition points or tiles in.
    public enum Direction: UInt16, AttributeEnum {
        case horizontal = 0
        case vertical = 1
        case pointingUp = 2
        case pointingDown = 3
        /// In an asset catalog, an image's right-to-left variant.
        case pointingLeft = 4
        /// In an asset catalog, an image's left-to-right variant.
        case pointingRight = 5

        public var description: String {
            switch self {
                case .horizontal: return "Horizontal"
                case .vertical: return "Vertical"
                case .pointingUp: return "Pointing Up"
                case .pointingDown: return "Pointing Down"
                case .pointingLeft: return "Pointing Left"
                case .pointingRight: return "Pointing Right"
            }
        }
    }

    /// The interaction state a rendition is drawn for.
    public enum State: UInt16, AttributeEnum {
        case normal = 0
        case rollover = 1
        case pressed = 2
        case disabled = 4
        case deeplyPressed = 5

        /// Obsolete, kept so historical keys round-trip.
        case obsolete_inactive = 3

        public var description: String {
            switch self {
                case .normal: return "Normal"
                case .rollover: return "Rollover"
                case .pressed: return "Pressed"
                case .disabled: return "Disabled"
                case .deeplyPressed: return "Deeply Pressed"
                case .obsolete_inactive: return "Inactive (Obsolete)"
            }
        }
    }

    /// Whether the rendition's containing window is active.
    public enum PresentationState: UInt16, AttributeEnum {
        case active = 0
        case inactive = 1
        case activeMain = 2

        public var description: String {
            switch self {
                case .active: return "Active"
                case .inactive: return "Inactive"
                case .activeMain: return "Active Main"
            }
        }
    }

}
