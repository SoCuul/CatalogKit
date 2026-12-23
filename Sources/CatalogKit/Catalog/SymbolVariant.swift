import Foundation

/// One SF Symbol: the grid of vector glyphs a name holds across weights and sizes, for one set of traits.
///
/// A catalog doesn't group a symbol's cells, so a variant gathers the renditions that share its name and traits.
/// A name has one variant for each locale, layout direction or appearance it's authored for.
///
/// ```swift
/// for variant in catalog.symbolVariants where variant.name == "house" {
///     print(variant.cells.count)
/// }
/// ```
public struct SymbolVariant: Identifiable, Sendable {

    /// A variant's name and shared traits, which together tell it apart from every other variant.
    public struct ID: Hashable, Sendable {
        public var name: String
        public var traits: RenditionKey
    }


    // MARK: -

    public let name: String

    /// The key every cell shares, with the two glyph axes cleared.
    public let traits: RenditionKey

    /// Every drawn cell, by size and then weight.
    ///
    /// Usually the three weights at ``RenditionKey/GlyphSize/small`` CoreUI interpolates the rest from, sometimes all 27.
    public let cells: [Rendition]

    public var id: ID { ID(name: name, traits: traits) }


    // MARK: - Lifecycle

    public init(name: String, traits: RenditionKey, cells: [Rendition]) {
        self.name = name
        self.traits = traits
        self.cells = cells.sorted {
            ($0.key[.glyphSize], $0.key[.glyphWeight]) < ($1.key[.glyphSize], $1.key[.glyphWeight])
        }
    }


    // MARK: - Cells

    public subscript(weight: RenditionKey.GlyphWeight, size: RenditionKey.GlyphSize) -> Rendition? {
        cells.first { $0.key.glyphWeight == weight && $0.key.glyphSize == size }
    }

    static func traits(of key: RenditionKey) -> RenditionKey {
        var traits = key
        traits[.glyphWeight] = 0
        traits[.glyphSize] = 0

        return traits
    }

}


// MARK: - Grouping

extension Catalog {

    /// Every SF Symbol in the catalog, ordered by name.
    ///
    /// A symbol's rasterized copies aren't vector glyphs, so they're left out.
    public var symbolVariants: [SymbolVariant] {
        let grouped = Dictionary(grouping: renditions(of: .vectorGlyph)) {
            SymbolVariant.ID(name: $0.name, traits: SymbolVariant.traits(of: $0.key))
        }

        return grouped
            .map { SymbolVariant(name: $0.key.name, traits: $0.key.traits, cells: $0.value) }
            .sorted { ($0.name, $0.traits[.localization]) < ($1.name, $1.traits[.localization]) }
    }

}
