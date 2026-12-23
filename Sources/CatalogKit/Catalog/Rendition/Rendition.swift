/// One record of a catalog: the key it is filed under, and what its header and info list store.
///
/// A plain value that holds no content, which ``Catalog/content(of:)`` decodes when asked.
public struct Rendition: Identifiable, Hashable, Sendable {

    /// Which variant this is, and the rendition's identity within its catalog.
    public var key: RenditionKey

    /// The name of the asset this is filed under, or nil for one filed by element and part.
    public var assetName: String?

    /// The name the record itself carries, usually the file it was compiled from.
    public var sourceName: String

    /// What the record holds.
    public var kind: Kind

    /// The editable header fields of the record.
    public var attributes: Attributes

    /// What the stored payload is.
    public var payloadInfo: PayloadInfo

    /// The keys this record points at as stored: a link's target, a layer stack's layers.
    ///
    /// A link names its target's whole key.
    /// A layer's or a model part's key sets only what it needs to. See ``RenditionKey/matches(reference:)``.
    public var references: [RenditionKey]

    /// The size of the record in the catalog file, in bytes.
    public var sizeOnDisk: Int

    public var id: RenditionKey { key }

    /// The asset's name, or the record's own for a rendition no asset names.
    public var name: String { assetName ?? sourceName }

}
