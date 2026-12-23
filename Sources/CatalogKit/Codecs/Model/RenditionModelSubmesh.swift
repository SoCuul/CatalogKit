import Foundation
import ModelIO

/// One submesh of a model's mesh: an index buffer into the mesh's vertices, and the material it draws with.
public struct RenditionModelSubmesh: Hashable, Sendable {

    /// The format version the payload opens with.
    public var version: UInt32

    /// The ModelIO submesh name.
    public var name: String

    /// How many indices the index buffer holds.
    public var indexCount: UInt64

    /// How wide each index is.
    public var indexBitDepth: MDLIndexBitDepth

    /// How the indices join vertices into primitives.
    public var geometryType: MDLGeometryType

    /// The index buffer's bytes.
    public var indices: Data

    /// The material the submesh draws with, or nil for a submesh stored without one.
    public var material: RenditionModelMaterial?

    /// The mesh whose vertices the indices point into, with its own submeshes left empty.
    ///
    /// Filled in when the catalog decodes the submesh, and never written back.
    public internal(set) var mesh: RenditionModelReference<RenditionModelMesh>?

    public init(
        version: UInt32 = 1,
        name: String,
        indexCount: UInt64,
        indexBitDepth: MDLIndexBitDepth,
        geometryType: MDLGeometryType,
        indices: Data,
        material: RenditionModelMaterial? = nil
    ) {
        self.version = version
        self.name = name
        self.indexCount = indexCount
        self.indexBitDepth = indexBitDepth
        self.geometryType = geometryType
        self.indices = indices
        self.material = material
    }

}
