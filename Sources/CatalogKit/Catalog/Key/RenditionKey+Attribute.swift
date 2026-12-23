/// The typed values of one key attribute: every case named for display, and listable so a filter can offer them all.
public protocol AttributeEnum: CaseIterable, CustomStringConvertible {}

extension AttributeEnum {
    /// Every case's display name, in declaration order.
    public static var allDescriptions: [String] { allCases.map(\.description) }
}


// MARK: - Attribute

extension RenditionKey {

    /// One dimension of a key: a column to sort, filter or group by.
    ///
    /// The cases are in the order CoreUI writes a key's attributes, which is the order ``RenditionKey/pairs`` lists them in.
    /// ProKit's own three come last.
    public enum Attribute: Int, CaseIterable, Hashable, Sendable {
        case element
        case part
        case size
        case direction
        case value
        case previousValue
        case dimension1
        case dimension2
        case state
        case previousState
        case presentationState
        case layer
        case scale
        case idiom
        case subtype
        case sizeClassHorizontal
        case sizeClassVertical
        case memoryClass
        case graphicsClass
        case identifier
        case appearance
        case localization
        case displayGamut
        case deploymentTarget
        case glyphSize
        case glyphWeight
        case look
        case variant
        case tint

        /// The enum that names this attribute's values, when one exists.
        public var attributeType: (any AttributeEnum.Type)? { definition.type }

        /// Whether a ProKit key has this attribute.
        ///
        /// The rest are CoreUI's alone and always zero there.
        public var isStoredByProKit: Bool { definition.proKit != nil }

        func ordinal(in numbering: Numbering) -> UInt16? {
            switch numbering {
                case .coreUI: return definition.coreUI
                case .proKit: return definition.proKit
            }
        }

        init?(ordinal: UInt16, in numbering: Numbering) {
            let table = numbering == .coreUI ? Self.coreUIAttributes : Self.proKitAttributes
            guard let attribute = table[ordinal] else { return nil }

            self = attribute
        }


        // MARK: Definitions

        private struct Definition {
            var coreUI: UInt16?
            var proKit: UInt16?
            var type: (any AttributeEnum.Type)?
        }

        private static let coreUIAttributes = attributes(by: \.coreUI)
        private static let proKitAttributes = attributes(by: \.proKit)

        private static func attributes(by ordinal: KeyPath<Definition, UInt16?>) -> [UInt16: Attribute] {
            var attributes: [UInt16: Attribute] = [:]
            for attribute in allCases {
                guard let ordinal = attribute.definition[keyPath: ordinal] else { continue }

                attributes[ordinal] = attribute
            }

            return attributes
        }

        private var definition: Definition {
            switch self {
                case .element: .init(coreUI: 1, proKit: 1, type: Element.self)
                case .part: .init(coreUI: 2, proKit: 2, type: Part.self)
                case .size: .init(coreUI: 3, proKit: 3, type: Size.self)
                case .direction: .init(coreUI: 4, proKit: 4, type: Direction.self)
                case .value: .init(coreUI: 6, proKit: 6, type: Value.self)
                case .previousValue: .init(coreUI: 18, type: Value.self)
                case .dimension1: .init(coreUI: 8, proKit: 8)
                case .dimension2: .init(coreUI: 9, proKit: 9)
                case .state: .init(coreUI: 10, proKit: 10, type: State.self)
                case .previousState: .init(coreUI: 19, type: State.self)
                case .presentationState: .init(coreUI: 14, type: PresentationState.self)
                case .layer: .init(coreUI: 11, proKit: 11, type: Layer.self)
                case .scale: .init(coreUI: 12, proKit: 12, type: Scale.self)
                case .idiom: .init(coreUI: 15, type: Idiom.self)
                case .subtype: .init(coreUI: 16)
                case .sizeClassHorizontal: .init(coreUI: 20, type: SizeClass.self)
                case .sizeClassVertical: .init(coreUI: 21, type: SizeClass.self)
                case .memoryClass: .init(coreUI: 22, type: MemoryClass.self)
                case .graphicsClass: .init(coreUI: 23, type: GraphicsClass.self)
                case .identifier: .init(coreUI: 17)
                case .appearance: .init(coreUI: 7, type: Appearance.self)
                case .localization: .init(coreUI: 13)
                case .displayGamut: .init(coreUI: 24, type: DisplayGamut.self)
                case .deploymentTarget: .init(coreUI: 25, type: DeploymentTarget.self)
                case .glyphSize: .init(coreUI: 27, type: GlyphSize.self)
                case .glyphWeight: .init(coreUI: 26, type: GlyphWeight.self)
                case .look: .init(proKit: 0, type: Look.self)
                // Has a slot in CoreUI's keys too, but only ProKit sets it
                case .variant: .init(coreUI: 5, proKit: 5, type: Variant.self)
                case .tint: .init(proKit: 7)
            }
        }
    }

    enum Numbering: Sendable {
        case coreUI
        case proKit
    }

}
