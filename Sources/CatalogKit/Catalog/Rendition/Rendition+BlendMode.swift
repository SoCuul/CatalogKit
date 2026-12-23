import CoreGraphics

extension Rendition.Attributes {

    /// A compositing mode: a `CGBlendMode`, or a raw value CoreGraphics doesn't name.
    public enum BlendMode: RawRepresentable, Codable, Hashable, CustomStringConvertible, Sendable {

        /// A mode CoreGraphics names.
        case known(CGBlendMode)

        /// A raw value CoreGraphics doesn't name, written back unchanged.
        case unknown(Int32)

        /// Every mode CoreGraphics names, in raw-value order, which is what a picker offers.
        ///
        /// A rendition carrying an ``unknown(_:)`` value isn't in here, but offer it alongside anyway.
        public static let allKnown: [BlendMode] = (0 ... 27)
            .compactMap { CGBlendMode(rawValue: $0) }
            .map { .known($0) }

        /// Every known mode, organized into groups for displaying in a menu.
        ///
        /// An empty heading is a group that stands without one.
        public static let grouped = iconRenderingGrouped + [
            ("Compositing", [
                .known(.clear), .known(.copy), .known(.sourceIn), .known(.sourceOut),
                .known(.sourceAtop), .known(.destinationOver), .known(.destinationIn),
                .known(.destinationOut), .known(.destinationAtop), .known(.xor),
            ]),
        ]

        /// The modes a layer of a layered icon can use, organized into groups for displaying in a menu.
        ///
        /// IconRendering refuses the compositing modes for such a layer and draws it as `.normal` instead.
        public static let iconRenderingGrouped: [(title: String, options: [BlendMode])] = [
            ("", [.known(.normal)]),
            ("Darker", [.known(.darken), .known(.multiply), .known(.colorBurn), .known(.plusDarker)]),
            ("Lighter", [.known(.lighten), .known(.screen), .known(.colorDodge), .known(.plusLighter)]),
            ("Contrast", [.known(.overlay), .known(.hardLight), .known(.softLight)]),
            ("Comparative", [.known(.difference), .known(.exclusion)]),
            ("Color", [.known(.hue), .known(.saturation), .known(.color), .known(.luminosity)]),
        ]

        /// Wraps a stored value, keeping one CoreGraphics doesn't name as ``unknown(_:)``.
        public init(rawValue: Int32) {
            // A C enum's init takes any number, so the range is what tells a named mode apart
            if (0 ... 27).contains(rawValue), let mode = CGBlendMode(rawValue: rawValue) {
                self = .known(mode)
            }
            else {
                self = .unknown(rawValue)
            }
        }

        /// The value the record stores.
        public var rawValue: Int32 {
            switch self {
                case .known(let mode): return mode.rawValue
                case .unknown(let value): return value
            }
        }

        public var description: String {
            guard case .known(let mode) = self else { return "Blend \(rawValue)" }

            switch mode {
                case .normal: return "Normal"
                case .multiply: return "Multiply"
                case .screen: return "Screen"
                case .overlay: return "Overlay"
                case .darken: return "Darken"
                case .lighten: return "Lighten"
                case .colorDodge: return "Color Dodge"
                case .colorBurn: return "Color Burn"
                case .softLight: return "Soft Light"
                case .hardLight: return "Hard Light"
                case .difference: return "Difference"
                case .exclusion: return "Exclusion"
                case .hue: return "Hue"
                case .saturation: return "Saturation"
                case .color: return "Color"
                case .luminosity: return "Luminosity"
                case .clear: return "Clear"
                case .copy: return "Copy"
                case .sourceIn: return "Source In"
                case .sourceOut: return "Source Out"
                case .sourceAtop: return "Source Atop"
                case .destinationOver: return "Dest Over"
                case .destinationIn: return "Dest In"
                case .destinationOut: return "Dest Out"
                case .destinationAtop: return "Dest Atop"
                case .xor: return "XOR"
                case .plusDarker: return "Plus Darker"
                case .plusLighter: return "Plus Lighter"
                default: return "Blend \(rawValue)"
            }
        }
    }

}
