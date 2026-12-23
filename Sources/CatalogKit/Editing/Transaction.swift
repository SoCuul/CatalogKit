import CoreGraphics
import Foundation

/// One batch of edits, applied in the order they were asked for.
///
/// ```swift
/// try catalog.edit("Replace Image") { edit in
///     edit.setContent(.image(image), of: key)
///     edit.remove(staleKey)
/// }
/// ```
public struct Transaction {

    enum Operation {
        case setContent(RenditionContent, RenditionKey)
        case setAttributes(Rendition.Attributes, RenditionKey)
        case remove(RenditionKey)
        case insert(Insertion)
        case renameAsset(String, String)
        case setThemeColor(ThemeColor)
        case setThemeFont(ThemeFont)
        case setThemeFontSize(ThemeFontSize)
        case removeThemeColor(ThemeColor.ID)
        case removeThemeFont(String)
        case removeThemeFontSize(String)
        case setGlobals(CatalogGlobals?)
    }

    struct Insertion {
        var key: RenditionKey

        var record: Data?

        var kind: Rendition.Kind
        var isRekeyed: Bool
        var isFromProKit: Bool
        var assetName: String?
        var assetBaseKey: RenditionKey?
        var hotSpot: CGPoint

        var appearance: NamedIdentifier?
        var localization: NamedIdentifier?
    }


    // MARK: -

    private(set) var operations: [Operation] = []


    // MARK: - Renditions

    /// Stores `content` in the rendition under `key`, which keeps its kind and attributes.
    public mutating func setContent(_ content: RenditionContent, of key: RenditionKey) {
        operations.append(.setContent(content, key))
    }

    /// Stores `attributes` in the record under `key`, leaving its content as it is.
    public mutating func setAttributes(_ attributes: Rendition.Attributes, of key: RenditionKey) {
        operations.append(.setAttributes(attributes, key))
    }

    public mutating func remove(_ key: RenditionKey) {
        operations.append(.remove(key))
    }

    /// Copies the rendition under `key` in `source` into the catalog.
    ///
    /// The copy keeps the asset name, appearance name and localization name it has there.
    ///
    /// - Parameters:
    ///   - key: Where the rendition is filed in `source`.
    ///   - source: The catalog to copy from.
    ///   - newKey: Where to file the copy, for when `key` is taken or names an identifier that is.
    ///     A rendition that points at other records can't be filed anew.
    public mutating func insert(_ key: RenditionKey, from source: Catalog, as newKey: RenditionKey? = nil) {
        let rendition = source.renditions[key]
        let facet = source.facets.first { $0.name == rendition?.assetName }
        let target = newKey ?? key

        operations.append(.insert(Insertion(
            key: target,
            record: source.storedRecord(of: key),
            kind: rendition?.kind ?? .unsupported,
            isRekeyed: target != key,
            isFromProKit: source.keyFormat.isProKit,
            assetName: facet?.name,
            assetBaseKey: facet?.baseKey,
            hotSpot: facet?.hotSpot ?? .zero,
            appearance: source.appearances.first { $0.identifier == target[.appearance] },
            localization: source.localizations.first { $0.identifier == target[.localization] }
        )))
    }


    // MARK: - Names and theme tables

    /// Files the asset named `name` under `newName`.
    ///
    /// Its renditions keep their keys.
    /// Whatever holds the old name is rewritten to hold the new one: a group's members, a gradient's stops, a layer's fill.
    /// A layer stack's parts, filed as `name/…` and `name_Assets/…`, are renamed with it.
    public mutating func renameAsset(_ name: String, to newName: String) {
        operations.append(.renameAsset(name, newName))
    }

    /// Files `color` under its id, over the one already there if any.
    public mutating func setThemeColor(_ color: ThemeColor) {
        operations.append(.setThemeColor(color))
    }

    /// Files `font` under its selector, over the one already there if any.
    public mutating func setThemeFont(_ font: ThemeFont) {
        operations.append(.setThemeFont(font))
    }

    /// Files `size` under its selector, over the one already there if any.
    public mutating func setThemeFontSize(_ size: ThemeFontSize) {
        operations.append(.setThemeFontSize(size))
    }

    /// Removes the theme color filed under `id`.
    public mutating func removeThemeColor(_ id: ThemeColor.ID) {
        operations.append(.removeThemeColor(id))
    }

    /// Removes the theme font filed under `selector`.
    public mutating func removeThemeFont(selector: String) {
        operations.append(.removeThemeFont(selector))
    }

    /// Removes the theme font size filed under `selector`.
    public mutating func removeThemeFontSize(selector: String) {
        operations.append(.removeThemeFontSize(selector))
    }

    /// Replaces the catalog's globals, or removes them when `globals` is nil.
    public mutating func setGlobals(_ globals: CatalogGlobals?) {
        operations.append(.setGlobals(globals))
    }

}
