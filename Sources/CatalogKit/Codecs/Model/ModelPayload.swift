import Foundation
import ModelIO

enum ModelPayload {

    private struct Reader {

        private let data: Data
        private var offset = 0

        var isAtEnd: Bool { offset >= data.count }

        init(_ data: Data) {
            self.data = Data(data)
        }

        mutating func integer<T: FixedWidthInteger>(_ type: T.Type = T.self) -> T? {
            guard let value = data.readLE(at: offset, as: T.self) else { return nil }

            offset += MemoryLayout<T>.size
            return value
        }

        mutating func float() -> Float? {
            integer(UInt32.self).map(Float.init(bitPattern:))
        }

        mutating func double() -> Double? {
            integer(UInt64.self).map(Double.init(bitPattern:))
        }

        mutating func bytes<T: FixedWidthInteger>(_ count: T) -> Data? {
            guard let length = Int(exactly: count), length >= 0, length <= data.count - offset else { return nil }

            let start = offset
            offset += length
            return data.subdata(in: start ..< offset)
        }

        mutating func string<T: FixedWidthInteger>(_ length: T) -> String? {
            bytes(length).map { String(decoding: $0, as: UTF8.self) }
        }

        mutating func magic(_ fourCC: String) -> Bool {
            integer(UInt32.self) == fourCC.fourCC
        }

        mutating func key(_ format: RenditionKey.Format) -> RenditionKey? {
            guard let length = integer(UInt32.self), let bytes = bytes(length) else { return nil }

            var tokens: [KeyToken] = []
            var offset = 0
            while let attribute: UInt16 = bytes.readLE(at: offset), attribute != 0,
                  let value: UInt16 = bytes.readLE(at: offset + 2)
            {
                tokens.append(KeyToken(attribute: attribute, value: value))
                offset += 4
            }

            return format.key(tokens)
        }

        mutating func keys(_ count: UInt64, _ format: RenditionKey.Format) -> [RenditionKey]? {
            var keys: [RenditionKey] = []
            for _ in 0 ..< count {
                guard let key = key(format) else { return nil }

                keys.append(key)
            }

            return keys
        }

    }


    // MARK: - Asset

    static func asset(from payload: Data, format: RenditionKey.Format) -> RenditionModelAsset? {
        var reader = Reader(payload)
        guard reader.magic("MODA"),
              let version = reader.integer(UInt32.self),
              let count = reader.integer(UInt64.self),
              let keys = reader.keys(count, format)
                else { return nil }

        return RenditionModelAsset(version: version, meshKeys: keys)
    }

    static func data(for asset: RenditionModelAsset, format: RenditionKey.Format) -> Data {
        var data = Data()
        data.appendLE("MODA".fourCC)
        data.appendLE(asset.version)
        data.appendLE(UInt64(asset.meshKeys.count))
        append(asset.meshKeys, format, to: &data)

        return data
    }


    // MARK: - Mesh

    static func mesh(from payload: Data, format: RenditionKey.Format) -> RenditionModelMesh? {
        var reader = Reader(payload)
        guard reader.magic("MODM"),
              let version = reader.integer(UInt32.self),
              let nameLength = reader.integer(UInt32.self),
              let vertexCount = reader.integer(UInt64.self),
              let attributeCount = reader.integer(UInt64.self),
              let layoutCount = reader.integer(UInt64.self),
              let bufferCount = reader.integer(UInt64.self),
              let submeshKeyCount = reader.integer(UInt64.self),
              let name = reader.string(nameLength)
                else { return nil }

        var attributes: [RenditionModelMesh.Attribute] = []
        for _ in 0 ..< attributeCount {
            // The stride and the vertex copy after the name are both derived from the buffers
            guard let format = reader.integer(UInt64.self),
                  let stride = reader.integer(UInt64.self),
                  let offset = reader.integer(UInt64.self),
                  let bufferIndex = reader.integer(UInt32.self),
                  let attributeNameLength = reader.integer(UInt32.self),
                  let attributeName = reader.string(attributeNameLength),
                  stride.multipliedReportingOverflow(by: vertexCount).overflow == false,
                  reader.bytes(stride * vertexCount) != nil
                    else { return nil }

            attributes.append(RenditionModelMesh.Attribute(
                name: attributeName,
                format: MDLVertexFormat(rawValue: UInt(format)) ?? .invalid,
                offset: offset,
                bufferIndex: bufferIndex
            ))
        }

        var strides: [UInt64] = []
        for _ in 0 ..< layoutCount {
            guard let stride = reader.integer(UInt64.self) else { return nil }
            strides.append(stride)
        }

        var buffers: [Data] = []
        for _ in 0 ..< bufferCount {
            guard let length = reader.integer(UInt64.self), let buffer = reader.bytes(length) else { return nil }
            buffers.append(buffer)
        }

        guard let submeshKeys = reader.keys(submeshKeyCount, format) else { return nil }

        return RenditionModelMesh(
            version: version,
            name: name,
            vertexCount: vertexCount,
            attributes: attributes,
            layoutStrides: strides,
            buffers: buffers,
            submeshKeys: submeshKeys
        )
    }

    static func data(for mesh: RenditionModelMesh, format: RenditionKey.Format) -> Data {
        var data = Data()
        data.appendLE("MODM".fourCC)
        data.appendLE(mesh.version)
        data.appendLE(UInt32(mesh.name.utf8.count))
        data.appendLE(mesh.vertexCount)
        data.appendLE(UInt64(mesh.attributes.count))
        data.appendLE(UInt64(mesh.layoutStrides.count))
        data.appendLE(UInt64(mesh.buffers.count))
        data.appendLE(UInt64(mesh.submeshKeys.count))
        data.append(contentsOf: mesh.name.utf8)

        for attribute in mesh.attributes {
            let index = Int(attribute.bufferIndex)
            let stride = mesh.layoutStrides.indices.contains(index) ? mesh.layoutStrides[index] : 0
            data.appendLE(UInt64(attribute.format.rawValue))
            data.appendLE(stride)
            data.appendLE(attribute.offset)
            data.appendLE(attribute.bufferIndex)
            data.appendLE(UInt32(attribute.name.utf8.count))
            data.append(contentsOf: attribute.name.utf8)

            // Always the buffer's full length, so an attribute past offset zero ends in zeros
            let buffer = mesh.buffers.indices.contains(index) ? mesh.buffers[index] : Data()
            var copy = Data(count: Int(stride * mesh.vertexCount))
            let start = min(Int(attribute.offset), buffer.count)
            let available = buffer.subdata(in: start ..< min(buffer.count, start + copy.count))
            copy.replaceSubrange(0 ..< available.count, with: available)
            data.append(copy)
        }

        for stride in mesh.layoutStrides {
            data.appendLE(stride)
        }

        for buffer in mesh.buffers {
            data.appendLE(UInt64(buffer.count))
            data.append(buffer)
        }

        append(mesh.submeshKeys, format, to: &data)

        return data
    }


    // MARK: - Submesh

    static func submesh(from payload: Data) -> RenditionModelSubmesh? {
        var reader = Reader(payload)
        guard reader.magic("MODS"),
              let version = reader.integer(UInt32.self),
              let indexCount = reader.integer(UInt64.self),
              let bitDepth = reader.integer(UInt64.self),
              let geometryType = reader.integer(UInt64.self),
              let nameLength = reader.integer(UInt32.self),
              let indexLength = reader.integer(UInt64.self),
              reader.integer(UInt8.self) != nil,
              let name = reader.string(nameLength),
              let indices = reader.bytes(indexLength)
                else { return nil }

        var submesh = RenditionModelSubmesh(
            version: version,
            name: name,
            indexCount: indexCount,
            indexBitDepth: MDLIndexBitDepth(rawValue: UInt(bitDepth)) ?? .invalid,
            geometryType: MDLGeometryType(rawValue: Int(geometryType)) ?? .triangles,
            indices: indices
        )

        if !reader.isAtEnd {
            guard let material = material(from: &reader) else { return nil }
            submesh.material = material
        }

        return submesh
    }

    static func data(for submesh: RenditionModelSubmesh) -> Data {
        var data = Data()
        data.appendLE("MODS".fourCC)
        data.appendLE(submesh.version)
        data.appendLE(submesh.indexCount)
        data.appendLE(UInt64(submesh.indexBitDepth.rawValue))
        data.appendLE(UInt64(submesh.geometryType.rawValue))
        data.appendLE(UInt32(submesh.name.utf8.count))
        data.appendLE(UInt64(submesh.indices.count))

        // The header's last byte, always zero
        data.appendLE(UInt8(0))
        data.append(contentsOf: submesh.name.utf8)
        data.append(submesh.indices)

        if let material = submesh.material {
            append(material, to: &data)
        }

        return data
    }


    // MARK: - Material

    private static func material(from reader: inout Reader) -> RenditionModelMaterial? {
        guard let face = reader.integer(UInt64.self),
              let nameLength = reader.integer(UInt32.self),
              let count = reader.integer(UInt64.self),
              let name = reader.string(nameLength),
              let functionLength = reader.integer(UInt64.self),
              let function = reader.string(functionLength)
                else { return nil }

        var properties: [RenditionModelMaterial.Property] = []
        for _ in 0 ..< count {
            guard let semantic = reader.integer(UInt64.self),
                  let type = reader.integer(UInt64.self),
                  let propertyNameLength = reader.integer(UInt64.self),
                  let valueLength = reader.integer(UInt64.self),
                  let propertyName = reader.string(propertyNameLength),
                  let bytes = reader.bytes(valueLength)
                    else { return nil }

            let propertyType = MDLMaterialPropertyType(rawValue: UInt(type)) ?? .none
            properties.append(RenditionModelMaterial.Property(
                name: propertyName,
                semantic: MDLMaterialSemantic(rawValue: UInt(semantic)) ?? .userDefined,
                value: value(of: propertyType, from: bytes) ?? .other(type: propertyType, bytes: bytes)
            ))
        }

        return RenditionModelMaterial(
            name: name,
            face: MDLMaterialFace(rawValue: UInt(face)) ?? .front,
            scatteringFunction: function,
            properties: properties
        )
    }

    private static func append(_ material: RenditionModelMaterial, to data: inout Data) {
        data.appendLE(UInt64(material.face.rawValue))
        data.appendLE(UInt32(material.name.utf8.count))
        data.appendLE(UInt64(material.properties.count))
        data.append(contentsOf: material.name.utf8)
        data.appendLE(UInt64(material.scatteringFunction.utf8.count))
        data.append(contentsOf: material.scatteringFunction.utf8)

        for property in material.properties {
            let value = bytes(of: property.value)
            data.appendLE(UInt64(property.semantic.rawValue))
            data.appendLE(UInt64(property.value.type.rawValue))
            data.appendLE(UInt64(property.name.utf8.count))
            data.appendLE(UInt64(value.count))
            data.append(contentsOf: property.name.utf8)
            data.append(value)
        }
    }

    private static func value(
        of type: MDLMaterialPropertyType,
        from bytes: Data
    ) -> RenditionModelMaterial.Property.Value? {
        var reader = Reader(bytes)
        let value: RenditionModelMaterial.Property.Value?

        switch type {
            case .string:
                value = reader.string(bytes.count).map { .string($0) }

            case .color:
                guard reader.bytes(12) != nil, let count = reader.integer(UInt32.self) else { return nil }
                let components = (0 ..< count).compactMap { _ in reader.double() }
                value = components.count == count ? .color(components) : nil

            case .float:
                value = reader.float().map { .float($0) }

            case .float2:
                let scalars = floats(2, from: &reader)
                value = scalars.map { .float2(SIMD2($0)) }

            case .float3:
                let scalars = floats(3, from: &reader)
                value = scalars.map { .float3(SIMD3($0)) }

            case .float4:
                let scalars = floats(4, from: &reader)
                value = scalars.map { .float4(SIMD4($0)) }

            case .matrix44:
                guard reader.bytes(4) != nil, let scalars = floats(16, from: &reader) else { return nil }
                value = .matrix(stride(from: 0, to: 16, by: 4).map { SIMD4(scalars[$0 ..< $0 + 4]) })

            default:
                return nil
        }

        return reader.isAtEnd ? value : nil
    }

    private static func floats(_ count: Int, from reader: inout Reader) -> [Float]? {
        let scalars = (0 ..< count).compactMap { _ in reader.float() }
        return scalars.count == count ? scalars : nil
    }

    private static func bytes(of value: RenditionModelMaterial.Property.Value) -> Data {
        var data = Data()

        switch value {
            case .string(let string):
                data.append(contentsOf: string.utf8)

            case .color(let components):
                data.append(Data(count: 12))
                data.appendLE(UInt32(components.count))
                for component in components { data.appendLE(component.bitPattern) }

            case .float(let scalar):
                data.appendLE(scalar.bitPattern)

            case .float2(let vector):
                appendFloats([vector.x, vector.y], to: &data)

            case .float3(let vector):
                appendFloats([vector.x, vector.y, vector.z], to: &data)

            case .float4(let vector):
                appendFloats([vector.x, vector.y, vector.z, vector.w], to: &data)

            case .matrix(let columns):
                data.append(Data(count: 4))
                for column in columns.prefix(4) { appendFloats([column.x, column.y, column.z, column.w], to: &data) }

            case .other(_, let bytes):
                data.append(bytes)
        }

        return data
    }

    private static func appendFloats(_ scalars: [Float], to data: inout Data) {
        for scalar in scalars { data.appendLE(scalar.bitPattern) }
    }


    // MARK: - Keys

    private static func append(_ keys: [RenditionKey], _ format: RenditionKey.Format, to data: inout Data) {
        for key in keys {
            let tokens = format.tokens(key)
            data.appendLE(UInt32(tokens.count * 4 + 4))
            for token in tokens {
                data.appendLE(token.attribute)
                data.appendLE(token.value)
            }
            data.appendLE(UInt32(0))
        }
    }

}
