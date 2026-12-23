import Foundation
import ModelIO

/// One mesh of a model: its vertex buffers, how to read them, and the keys of the submeshes that index into them.
public struct RenditionModelMesh: Hashable, Sendable {

    /// One per-vertex value, such as a position or a normal, and where it sits in the buffers.
    public struct Attribute: Hashable, Sendable {

        /// The ModelIO attribute name, such as `MDLVertexAttributePosition`.
        public var name: String

        /// The component type and count of each value.
        public var format: MDLVertexFormat

        /// Where the value sits in each vertex, in bytes from the start of its stride.
        public var offset: UInt64

        /// Which buffer holds the value, and so which stride steps through it.
        public var bufferIndex: UInt32

        public init(name: String, format: MDLVertexFormat, offset: UInt64 = 0, bufferIndex: UInt32 = 0) {
            self.name = name
            self.format = format
            self.offset = offset
            self.bufferIndex = bufferIndex
        }

    }


    // MARK: -

    /// The format version the payload opens with.
    public var version: UInt32

    /// The ModelIO mesh name.
    public var name: String

    /// How many vertices each buffer holds.
    public var vertexCount: UInt64

    /// The per-vertex values the buffers hold, such as positions and normals.
    public var attributes: [Attribute]

    /// The byte stride of each buffer, by buffer index.
    public var layoutStrides: [UInt64]

    /// The vertex buffers' bytes.
    public var buffers: [Data]

    /// The keys of the mesh's submeshes, as the record stores them.
    ///
    /// ``submeshes`` is what matched.
    public var submeshKeys: [RenditionKey]

    /// The mesh's submeshes as found in this catalog.
    ///
    /// Filled in when the catalog decodes the mesh, and never written back.
    public internal(set) var submeshes: [RenditionModelReference<RenditionModelSubmesh>] = []

    public init(
        version: UInt32 = 1,
        name: String,
        vertexCount: UInt64,
        attributes: [Attribute],
        layoutStrides: [UInt64],
        buffers: [Data],
        submeshKeys: [RenditionKey]
    ) {
        self.version = version
        self.name = name
        self.vertexCount = vertexCount
        self.attributes = attributes
        self.layoutStrides = layoutStrides
        self.buffers = buffers
        self.submeshKeys = submeshKeys
    }

}
