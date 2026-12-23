import AppKit
import Metal
import ModelIO
import SceneKit
import SceneKit.ModelIO

enum ModelScene {

    private static let cameraName = "CatalogKit.ModelScene.camera"


    // MARK: - Drawing

    static func asset(for content: RenditionContent) -> MDLAsset? {
        let meshes: [MDLMesh]

        switch content {
            case .modelAsset(let asset):
                meshes = asset.meshes.map { mesh($0.target, submeshes: $0.target.submeshes.map(\.target)) }

            case .modelMesh(let mesh):
                meshes = [self.mesh(mesh, submeshes: mesh.submeshes.map(\.target))]

            case .modelSubmesh(let submesh):
                meshes = submesh.mesh.map { [mesh($0.target, submeshes: [submesh])] } ?? []

            default:
                meshes = []
        }
        guard !meshes.isEmpty else { return nil }

        let asset = MDLAsset()
        meshes.forEach(asset.add)

        return asset
    }

    static func image(of asset: MDLAsset, pixelSize: CGSize) -> CGImage? {
        guard pixelSize.width >= 1, pixelSize.height >= 1,
              let device = MTLCreateSystemDefaultDevice()
                else { return nil }

        let scene = scene(for: asset)
        let renderer = SCNRenderer(device: device, options: nil)
        renderer.scene = scene
        renderer.autoenablesDefaultLighting = true
        renderer.pointOfView = scene.rootNode.childNode(withName: cameraName, recursively: false)

        let image = renderer.snapshot(atTime: 0, with: pixelSize, antialiasingMode: .multisampling4X)
        return image.cgImage(forProposedRect: nil, context: nil, hints: nil)
    }

    static func importedScene(for asset: MDLAsset) -> SCNScene {
        // SceneKit guesses a color space for a float vector, but takes a CGColor's components as is
        for mesh in asset.childObjects(of: MDLMesh.self).compactMap({ $0 as? MDLMesh }) {
            for case let submesh as MDLSubmesh in mesh.submeshes ?? [] {
                guard let material = submesh.material else { continue }

                for index in 0 ..< material.count {
                    guard let property = material[index],
                          [.baseColor, .emission].contains(property.semantic),
                          let color = vectorColor(property)
                            else { continue }

                    property.type = .color
                    property.color = color
                }
            }
        }

        let scene = SCNScene(mdlAsset: asset)
        scene.rootNode.enumerateHierarchy { node, _ in
            for material in node.geometry?.materials ?? [] {
                // ModelIO stores 0 for no occlusion, which SceneKit reads as fully occluded and draws black.
                // Any other value was set on purpose.
                if material.ambientOcclusion.contents as? NSNumber == 0 {
                    material.ambientOcclusion.contents = NSColor.white
                }

                // Without a normal map SceneKit still holds plain white, which it writes out as a normal
                if material.normal.contents is NSColor {
                    material.normal.contents = nil
                }
            }
        }

        return scene
    }

    private static func vectorColor(_ property: MDLMaterialProperty) -> CGColor? {
        let components: [CGFloat]
        switch property.type {
            case .float3: components = [property.float3Value.x, property.float3Value.y, property.float3Value.z, 1].map { CGFloat($0) }
            case .float4: components = [property.float4Value.x, property.float4Value.y, property.float4Value.z, property.float4Value.w].map { CGFloat($0) }
            default: return nil
        }

        return CGColorSpace(name: CGColorSpace.extendedSRGB).flatMap { CGColor(colorSpace: $0, components: components) }
    }

    static func scene(for asset: MDLAsset) -> SCNScene {
        let scene = importedScene(for: asset)
        scene.background.contents = NSColor.clear

        let (low, high) = scene.rootNode.boundingBox
        let lower = SIMD3<Float>(Float(low.x), Float(low.y), Float(low.z))
        let upper = SIMD3<Float>(Float(high.x), Float(high.y), Float(high.z))
        let center = (lower + upper) / 2
        let radius = max(simd_length(upper - lower) / 2, 0.001)

        let camera = SCNCamera()
        camera.fieldOfView = 30
        camera.zNear = Double(radius) / 100
        camera.zFar = Double(radius) * 100

        // Far enough back that the bounding sphere fits the field of view, from above and to the side
        let distance = radius / sin(Float(camera.fieldOfView / 2) * .pi / 180)
        let direction = simd_normalize(SIMD3<Float>(1, 0.8, 1.4))
        let node = SCNNode()
        node.name = cameraName
        node.camera = camera
        node.simdPosition = center + direction * distance
        node.simdLook(at: center)
        scene.rootNode.addChildNode(node)

        return scene
    }


    // MARK: - ModelIO

    private static func mesh(_ mesh: RenditionModelMesh, submeshes: [RenditionModelSubmesh]) -> MDLMesh {
        let descriptor = MDLVertexDescriptor()
        for (index, attribute) in mesh.attributes.enumerated() {
            descriptor.attributes[index] = MDLVertexAttribute(
                name: attribute.name,
                format: attribute.format,
                offset: Int(attribute.offset),
                bufferIndex: Int(attribute.bufferIndex)
            )
        }
        for (index, stride) in mesh.layoutStrides.enumerated() {
            descriptor.layouts[index] = MDLVertexBufferLayout(stride: Int(stride))
        }

        let allocator = MDLMeshBufferDataAllocator()
        let buffers = mesh.buffers.map { allocator.newBuffer(with: $0, type: .vertex) }
        let built = MDLMesh(
            vertexBuffers: buffers,
            vertexCount: Int(mesh.vertexCount),
            descriptor: descriptor,
            submeshes: submeshes.map { submesh($0, allocator: allocator) }
        )
        built.name = mesh.name

        if !mesh.attributes.contains(where: { $0.name == MDLVertexAttributeNormal }) {
            built.addNormals(withAttributeNamed: MDLVertexAttributeNormal, creaseThreshold: 0.5)
        }

        return built
    }

    private static func submesh(_ submesh: RenditionModelSubmesh, allocator: MDLMeshBufferAllocator) -> MDLSubmesh {
        MDLSubmesh(
            name: submesh.name,
            indexBuffer: allocator.newBuffer(with: submesh.indices, type: .index),
            indexCount: Int(submesh.indexCount),
            indexType: submesh.indexBitDepth,
            geometryType: submesh.geometryType,
            material: submesh.material.map(material)
        )
    }

    private static func material(_ material: RenditionModelMaterial) -> MDLMaterial {
        let functionClass = NSClassFromString(material.scatteringFunction) as? MDLScatteringFunction.Type
        let built = MDLMaterial(name: material.name, scatteringFunction: (functionClass ?? MDLScatteringFunction.self).init())
        built.materialFace = material.face

        for property in material.properties {
            if let converted = self.property(property) { built.setProperty(converted) }
        }

        return built
    }

    private static func property(_ property: RenditionModelMaterial.Property) -> MDLMaterialProperty? {
        let name = property.name
        let semantic = property.semantic

        switch property.value {
            case .string(let string):
                return MDLMaterialProperty(name: name, semantic: semantic, string: string)

            case .color(let components):
                guard let color = ModelScene.color(components) else { return nil }
                return MDLMaterialProperty(name: name, semantic: semantic, color: color)

            case .float(let scalar):
                return MDLMaterialProperty(name: name, semantic: semantic, float: scalar)

            case .float2(let vector):
                return MDLMaterialProperty(name: name, semantic: semantic, float2: vector)

            case .float3(let vector):
                return MDLMaterialProperty(name: name, semantic: semantic, float3: vector)

            case .float4(let vector):
                return MDLMaterialProperty(name: name, semantic: semantic, float4: vector)

            case .matrix(let columns):
                guard columns.count == 4 else { return nil }
                let matrix = simd_float4x4(columns[0], columns[1], columns[2], columns[3])
                return MDLMaterialProperty(name: name, semantic: semantic, matrix4x4: matrix)

            case .other:
                return nil
        }
    }

    static func color(_ components: [Double]) -> CGColor? {
        let scalars = components.map { CGFloat($0) }

        switch scalars.count {
            case 2: return CGColor(gray: scalars[0], alpha: scalars[1])
            case 4: return CGColor(srgbRed: scalars[0], green: scalars[1], blue: scalars[2], alpha: scalars[3])
            default: return nil
        }
    }

}


// MARK: - Content

extension RenditionContent {

    /// A model asset, mesh or submesh as a SceneKit scene with a camera framing it.
    ///
    /// Nil for any other content, and for a part whose references matched nothing.
    public var modelScene: SCNScene? { ModelScene.asset(for: self).map(ModelScene.scene) }

}
