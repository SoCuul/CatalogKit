import CCoreUI
import CoreGraphics
import Foundation
import SceneKit

enum ModelCodec: RenditionCodec {

    // Sparse keys are written by the numbering alone, so a fingerprint needs no catalog's slots
    private static let fingerprintFormat = RenditionKey.Format(ordinals: [], numbering: .coreUI)

    static let kinds: [Rendition.Kind] = [.modelAsset, .modelMesh, .modelSubmesh]

    private static let thumbnailSide: CGFloat = 128


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        let payload = context.record.payload

        switch context.rendition.kind {
            case .modelAsset:
                guard var asset = ModelPayload.asset(from: payload, format: context.format) else { return nil }

                asset.meshes = meshes(of: asset, in: context.catalog)
                return .modelAsset(asset)

            case .modelMesh:
                guard var mesh = ModelPayload.mesh(from: payload, format: context.format) else { return nil }

                mesh.submeshes = submeshes(of: mesh, in: context.catalog)
                return .modelMesh(mesh)

            case .modelSubmesh:
                guard var submesh = ModelPayload.submesh(from: payload) else { return nil }

                submesh.mesh = mesh(owning: context.key, in: context.catalog)
                return .modelSubmesh(submesh)

            default:
                return nil
        }
    }


    // MARK: - Parts

    static func references(of record: CSIRecord, format: RenditionKey.Format) -> [RenditionKey] {
        switch CSILayout(rawValue: record.header.layout) {
            case .modelAsset: return ModelPayload.asset(from: record.payload, format: format)?.meshKeys ?? []
            case .modelMesh: return ModelPayload.mesh(from: record.payload, format: format)?.submeshKeys ?? []
            default: return []
        }
    }

    private static func meshes(
        of asset: RenditionModelAsset,
        in catalog: Catalog
    ) -> [RenditionModelReference<RenditionModelMesh>] {
        var meshes: [RenditionModelReference<RenditionModelMesh>] = []
        for key in asset.meshKeys {
            guard let match = part(matching: key, among: catalog.renditions(of: .modelMesh)),
                  var mesh = mesh(under: match.key, in: catalog)
                    else { continue }

            mesh.submeshes = submeshes(of: mesh, in: catalog)
            meshes.append(RenditionModelReference(key: match.key, target: mesh))
        }

        return meshes
    }

    private static func submeshes(
        of mesh: RenditionModelMesh,
        in catalog: Catalog
    ) -> [RenditionModelReference<RenditionModelSubmesh>] {
        var submeshes: [RenditionModelReference<RenditionModelSubmesh>] = []
        for key in mesh.submeshKeys {
            guard let match = part(matching: key, among: catalog.renditions(of: .modelSubmesh)),
                  let payload = catalog.record(of: match.key)?.payload,
                  let submesh = ModelPayload.submesh(from: payload)
                    else { continue }

            submeshes.append(RenditionModelReference(key: match.key, target: submesh))
        }

        return submeshes
    }

    private static func mesh(
        owning key: RenditionKey,
        in catalog: Catalog
    ) -> RenditionModelReference<RenditionModelMesh>? {
        guard let submesh = catalog.renditions[key] else { return nil }

        for candidate in catalog.renditions(of: .modelMesh) {
            guard let mesh = mesh(under: candidate.key, in: catalog) else { continue }

            for reference in mesh.submeshKeys where part(matching: reference, among: [submesh]) != nil {
                return RenditionModelReference(key: candidate.key, target: mesh)
            }
        }

        return nil
    }

    private static func mesh(under key: RenditionKey, in catalog: Catalog) -> RenditionModelMesh? {
        guard let payload = catalog.record(of: key)?.payload else { return nil }

        return ModelPayload.mesh(from: payload, format: catalog.keyFormat)
    }

    private static func part(matching key: RenditionKey, among parts: [Rendition]) -> Rendition? {
        var unindexed: Rendition?
        for part in parts {
            // The mesh index, shared by a mesh and its submeshes, so two meshes' submesh 0 stay apart
            guard part.key.isVariant(of: key), part.key[.dimension1] == key[.dimension1] else { continue }

            if part.key[.dimension2] == key[.dimension2] { return part }
            if part.key[.dimension2] == 0, unindexed == nil { unindexed = part }
        }

        return unindexed
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        var record = context.record
        guard context.content.baseKind == context.original.baseKind,
              let payload = payload(of: context.content, format: context.format),
              record.replacePayload(with: payload)
                else { throw EditError(context.key, .unsupportedContent) }

        record.attributes = context.rendition.attributes

        return EncodeResult(record: record, key: context.key)
    }

    private static func payload(of content: RenditionContent, format: RenditionKey.Format) -> Data? {
        switch content {
            case .modelAsset(let asset): return ModelPayload.data(for: asset, format: format)
            case .modelMesh(let mesh): return ModelPayload.data(for: mesh, format: format)
            case .modelSubmesh(let submesh): return ModelPayload.data(for: submesh)
            default: return nil
        }
    }

}


// MARK: - Payload

extension ModelCodec: RenditionCodecPayload {

    static func payloadFingerprint(_ content: RenditionContent) -> Data? {
        payload(of: content, format: fingerprintFormat)
    }

}


// MARK: - Preview

extension ModelCodec: RenditionCodecPreview {

    static func preview(_ context: PreviewContext) -> CGImage? {
        guard let asset = ModelScene.asset(for: context.content) else { return nil }

        switch context.size {
            case .natural(let scale):
                let side = thumbnailSide * scale
                return ModelScene.image(of: asset, pixelSize: CGSize(width: side, height: side))

            case .pixels(let pixelSize):
                return ModelScene.image(of: asset, pixelSize: pixelSize)

            case .points(let pointSize, let scale):
                let pixelSize = CGSize(width: pointSize.width * scale, height: pointSize.height * scale)
                return ModelScene.image(of: asset, pixelSize: pixelSize)
        }
    }

}


// MARK: - Export

extension ModelCodec: RenditionCodecExport {

    static func isExportable(_ content: RenditionContent) -> Bool {
        ModelScene.asset(for: content) != nil
    }

    static func exportFileExtension(_ content: RenditionContent) -> String? {
        isExportable(content) ? "usdz" : nil
    }

    static func exportData(_ content: RenditionContent) throws(RenditionContent.ExportError) -> Data {
        guard let asset = ModelScene.asset(for: content) else { throw .unsupported }

        // SceneKit can only write to a URL
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }

        let file = directory.appendingPathComponent("Model.usdz")
        // SceneKit, since ModelIO can't write USDZ and its OBJ puts colors in a separate .mtl
        guard (try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)) != nil,
              ModelScene.importedScene(for: asset).write(to: file, delegate: nil),
              let data = try? Data(contentsOf: file)
                else { throw .failedToEncode }

        return data
    }

}
