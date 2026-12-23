import Foundation

/// A ModelIO asset, the root of a model: the keys of the meshes it's made of, and nothing else.
///
/// Transforms, hierarchy, cameras and lights aren't stored.
/// Each mesh is a separate rendition, a ``RenditionModelMesh``.
public struct RenditionModelAsset: Hashable, Sendable {

    /// The format version the payload opens with.
    public var version: UInt32

    /// The keys of the asset's meshes, as the record stores them.
    ///
    /// They leave unset the attributes the catalog's key format doesn't carry, so ``meshes`` gives the renditions they match.
    public var meshKeys: [RenditionKey]

    /// The asset's meshes as found in this catalog, each with its own submeshes resolved.
    ///
    /// Filled in when the catalog decodes the asset, and never written back.
    public internal(set) var meshes: [RenditionModelReference<RenditionModelMesh>] = []

    public init(version: UInt32 = 1, meshKeys: [RenditionKey]) {
        self.version = version
        self.meshKeys = meshKeys
    }

}
