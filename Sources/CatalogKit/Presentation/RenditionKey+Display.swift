import Foundation

extension RenditionKey.Attribute: Describable {

    public var title: String { labels.title }

    public var description: String { labels.description }

    /// Whether zero means the attribute doesn't apply, and so reads as nothing rather than "0".
    public var hideWhenDefault: Bool {
        switch self {
            case .idiom, .scale, .appearance, .displayGamut, .state, .value, .direction, .size, .layer,
                 .presentationState:
                return false
            default:
                return true
        }
    }

    /// Formats the value of this attribute in `key` for a user to read.
    ///
    /// - Parameters:
    ///   - key: The key to read the attribute from.
    ///   - catalog: The catalog `key` is from, which names what a key only numbers:
    ///     appearances, localizations, and a ProKit catalog's elements and parts.
    ///     Without it those read as the number.
    ///   - locale: The locale to name a localization's language in, as in `French (fr)`.
    ///     Without it a localization reads as the code the catalog stores, which is what a filter compares.
    ///
    /// - Returns: An empty string for a zero that means the attribute doesn't apply.
    public func displayValue(in key: RenditionKey, catalog: Catalog? = nil, locale: Locale? = nil) -> String {
        if hideWhenDefault && key[self] == 0 { return "" }

        if self == .localization, let locale, let code = catalog.flatMap({ name(of: key[self], in: key, from: $0) }) {
            return locale.languageName(code)
        }

        return valueName(in: key, catalog: catalog)
    }

    /// Names this attribute's value in `key`, zero included, for a list that files renditions under the value itself.
    public func valueName(in key: RenditionKey, catalog: Catalog? = nil) -> String {
        let raw = key[self]

        return catalog.flatMap { name(of: raw, in: key, from: $0) } ?? name(in: key) ?? "\(raw)"
    }

    // A value the catalog's own tables name, where the number means nothing outside the file
    private func name(of raw: UInt16, in key: RenditionKey, from catalog: Catalog) -> String? {
        switch self {
            case .appearance: return catalog.appearance(of: key)?.description
            case .localization: return catalog.localizations.first { $0.identifier == raw }?.name
            case .element: return catalog.proKitNames?.elements[raw]?.display
            case .part: return catalog.proKitNames?.parts[raw]?.display
            default: return nil
        }
    }

    // A value that means the same in every catalog
    private func name(in key: RenditionKey) -> String? {
        switch self {
            case .element: return key.isProKit ? nil : key.element?.description
            case .part: return key.isProKit ? nil : key.part?.description
            case .size: return key.size?.description
            case .direction: return key.direction?.description
            case .value: return key.value?.description
            case .previousValue: return key.previousValue?.description
            case .state: return key.isProKit ? key.proKitState?.description : key.state?.description
            case .previousState: return key.previousState?.description
            case .presentationState: return key.presentationState?.description
            case .layer: return key.layer?.description
            case .scale: return key.scale?.description
            case .idiom: return key.idiom?.description
            case .sizeClassHorizontal: return key.sizeClassHorizontal?.description
            case .sizeClassVertical: return key.sizeClassVertical?.description
            case .memoryClass: return key.memoryClass?.description
            case .graphicsClass: return key.graphicsClass?.description
            case .displayGamut: return key.displayGamut?.description
            case .deploymentTarget: return key.deploymentTarget?.description
            case .glyphSize: return key.glyphSize?.description
            case .glyphWeight: return key.glyphWeight?.description
            case .look: return key.look?.description
            case .variant: return key.proKitVariant?.description
            case .appearance: return key[.appearance] == 0 ? RenditionKey.Appearance.any.description : nil
            case .dimension1, .dimension2, .subtype, .identifier, .localization, .tint: return nil
        }
    }

    private var labels: (title: String, description: String) {
        switch self {
            case .idiom: ("Idiom", "The platform the rendition is authored for")
            case .scale: ("Scale", "The screen scale factor the artwork is drawn at")
            case .appearance: ("Appearance", "The system theme the artwork corresponds to")
            case .displayGamut: ("Display Gamut", "The display color gamut the rendition corresponds to")
            case .glyphWeight: ("Glyph Weight", "The symbol weight of the glyph")
            case .glyphSize: ("Glyph Size", "The symbol size of the glyph")
            case .graphicsClass: ("Graphics Class", "The minimum GPU family the rendition corresponds to")
            case .memoryClass: ("Memory Class", "The minimum device memory the rendition corresponds to")
            case .localization: ("Localization", "The language this rendition is localized for")
            case .deploymentTarget: ("Target", "The minimum OS generation the rendition corresponds to")
            case .state: ("State", "The interaction state the rendition corresponds to")
            case .value: ("Value", "The on, off or mixed value the rendition corresponds to")
            case .direction: ("Direction", "The orientation the rendition points or tiles in")
            case .size: ("Size", "The control size the rendition corresponds to")
            case .layer: ("Layer", "Which layer of a stacked element the rendition contributes to")
            case .sizeClassHorizontal: ("Size Class (H)", "The horizontal size class the rendition corresponds to")
            case .sizeClassVertical: ("Size Class (V)", "The vertical size class the rendition corresponds to")
            case .presentationState: ("Presentation", "Whether the window showing the rendition is active")
            case .dimension1: ("Dimension 1", "A free-form number separating unrelated assets that share a name")
            case .dimension2: ("Dimension 2", "A second free-form number separating assets that share a name")
            case .element: ("Element", "The kind of UI element the rendition corresponds to")
            case .part: ("Part", "Which part of that element the rendition draws")
            case .identifier: ("Identifier", "The catalog's own number for the asset this key belongs to")
            case .subtype: ("Subtype", "A further split within the idiom, such as a watch or Catalyst variant")
            case .previousValue: ("Previous Value", "The value the rendition animates away from")
            case .previousState: ("Previous State", "The interaction state the rendition animates away from")
            case .look: ("Look", "The ProKit color scheme the rendition is drawn for")
            case .variant: ("Variant", "The ProKit variant of the element, such as a bezel style")
            case .tint: ("Tint", "The ProKit color variant of the artwork")
        }
    }

}


// MARK: - Groups

extension RenditionKey.Attribute {

    /// The attributes in groups, most commonly used first, so a menu offering all of them reads as a handful of sections.
    public static let groups: [(title: String, attributes: [RenditionKey.Attribute])] = [
        ("General", [.scale, .appearance, .idiom, .subtype, .displayGamut, .localization]),
        ("Device", [.deploymentTarget, .graphicsClass, .memoryClass]),
        ("Theming", [
            .element,
            .part,
            .state,
            .value,
            .layer,
            .direction,
            .size,
            .presentationState,
            .previousState,
            .previousValue,
        ]),
        ("Symbol", [.glyphWeight, .glyphSize]),
        ("Other", [
            .sizeClassHorizontal,
            .sizeClassVertical,
            .identifier,
            .dimension1,
            .dimension2,
        ]),
        ("ProKit (Legacy)", [.look, .variant, .tint]),
    ]

    /// Every grouped attribute, the groups run together in display order.
    public static var ordered: [RenditionKey.Attribute] {
        var ordered: [RenditionKey.Attribute] = []
        for group in groups {
            ordered += group.attributes
        }

        return ordered
    }

    /// The title of the group this attribute is listed under.
    public var group: String? {
        Self.groups.first { $0.attributes.contains(self) }?.title
    }

}
