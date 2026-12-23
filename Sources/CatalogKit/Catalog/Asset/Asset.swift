import CoreGraphics

/// A named asset: one row of the catalog's name table, and every rendition filed under it.
///
/// A name with no renditions is still an asset, with an empty ``renditions``.
///
/// ```swift
/// for asset in catalog.assets where asset.kind == .imageSet {
///     print(asset.name, asset.renditions.count)
/// }
/// ```
public struct Asset: Identifiable, Sendable {

    /// The name, unique within a catalog.
    public var name: String

    /// The key a lookup by name starts from.
    ///
    /// Its ``RenditionKey/Attribute/identifier`` is what files a rendition under this asset.
    public var baseKey: RenditionKey

    /// A cursor's hot spot, zero for anything else.
    public var hotSpot: CGPoint

    /// Which sort of asset this is.
    public var kind: Kind

    /// Every rendition of the asset: each scale, appearance, locale and size it was authored for.
    public var renditions: [Rendition]

    public var id: String { name }

}
