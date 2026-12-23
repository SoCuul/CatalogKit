import Foundation
import ModelIO

/// The material a submesh draws with: its scattering function, and that function's properties.
///
/// CoreUI stores only the properties the scattering function defines, and a texture as its file name alone.
/// Its reader ignores ``face``.
public struct RenditionModelMaterial: Hashable, Sendable {

    /// One material property: a semantic, and a value of one of ModelIO's property types.
    public struct Property: Hashable, Sendable {

        /// A property's value, in one of ModelIO's property types.
        ///
        /// `MDLMaterialPropertyType` is the type word each one is filed under.
        public enum Value: Hashable, Sendable {
            /// A string, which is also how a texture is stored: as the file name ModelIO looks it up by.
            case string(String)

            /// Components in the color's own space, alpha last.
            ///
            /// CoreUI reads four back as sRGB.
            case color([Double])

            case float(Float)
            case float2(SIMD2<Float>)
            case float3(SIMD3<Float>)
            case float4(SIMD4<Float>)

            /// A 4×4 matrix, as its four columns.
            case matrix([SIMD4<Float>])

            /// A type CoreUI stores no value for: none, a URL, a texture object or a buffer.
            ///
            /// `bytes` is whatever the record held anyway, typically nothing.
            case other(type: MDLMaterialPropertyType, bytes: Data)

            /// The type word the value is filed under.
            public var type: MDLMaterialPropertyType {
                switch self {
                    case .string: return .string
                    case .color: return .color
                    case .float: return .float
                    case .float2: return .float2
                    case .float3: return .float3
                    case .float4: return .float4
                    case .matrix: return .matrix44
                    case .other(let type, _): return type
                }
            }
        }


        // MARK: -

        /// The ModelIO property name, such as `baseColor`.
        public var name: String

        /// What the property feeds in the scattering function.
        public var semantic: MDLMaterialSemantic

        public var value: Value

        public init(name: String, semantic: MDLMaterialSemantic, value: Value) {
            self.name = name
            self.semantic = semantic
            self.value = value
        }

    }


    // MARK: -

    /// The ModelIO material name.
    public var name: String

    /// Which side of a face the material draws on.
    public var face: MDLMaterialFace

    /// The Objective-C class name of the scattering function, such as `MDLPhysicallyPlausibleScatteringFunction`.
    public var scatteringFunction: String

    /// The properties in the order the record stores them.
    public var properties: [Property]

    public init(
        name: String,
        face: MDLMaterialFace = .front,
        scatteringFunction: String = "MDLPhysicallyPlausibleScatteringFunction",
        properties: [Property]
    ) {
        self.name = name
        self.face = face
        self.scatteringFunction = scatteringFunction
        self.properties = properties
    }

}
