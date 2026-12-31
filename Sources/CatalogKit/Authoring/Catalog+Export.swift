import CoreGraphics
import Foundation
import UniformTypeIdentifiers

extension Catalog {

    public typealias ExportError = RenditionContent.ExportError

    /// Reads the format of the image file stored under `key`.
    ///
    /// ``Rendition/PayloadInfo/pixelFormat`` only marks that a file is stored, and can disagree with the file itself.
    ///
    /// - Returns: The file's type, or nil for an ordinary bitmap.
    public func storedImageFileType(of key: RenditionKey) -> UTType? {
        storedImageFile(of: key)?.container.type
    }

    /// Checks whether the rendition under `key` can be exported.
    ///
    /// - Returns: `true` when ``export(_:to:)`` has a file to write for it.
    public func isExportable(_ key: RenditionKey) -> Bool {
        if storedImageFile(of: key) != nil { return true }

        return (try? content(of: key))?.isExportable ?? false
    }

    /// Picks the file extension the rendition under `key` exports with.
    ///
    /// - Returns: A stored image file's own, a blob's from its ``Rendition/Attributes/utiType``,
    ///   and ``RenditionContent/exportFileExtension`` otherwise.
    public func exportFileExtension(of key: RenditionKey) -> String? {
        if let file = storedImageFile(of: key) { return file.container.type.preferredFilenameExtension }
        guard let rendition = renditions[key], let content = try? content(of: key) else { return nil }

        return exportFileExtension(of: content, from: rendition)
    }

    private func exportFileExtension(of content: RenditionContent, from rendition: Rendition) -> String? {
        if case .rawData = content,
           let fromType = rendition.attributes.utiType.flatMap({ UTType($0) })?.preferredFilenameExtension
        {
            return fromType
        }

        return content.exportFileExtension
    }

    /// Encodes the rendition under `key` as the file it exports to.
    ///
    /// - Returns: The stored file for a record holding one, a PNG tagged with the stored ``Rendition/PayloadInfo/orientation`` for a bitmap,
    ///   and ``RenditionContent/exportData()`` otherwise.
    ///
    /// - Throws: ``RenditionContent/ExportError/unsupported`` when there's no rendition under `key`, or it has no file form.
    public func exportData(of key: RenditionKey) throws(ExportError) -> Data {
        guard let rendition = renditions[key] else { throw .unsupported }

        return try pendingExport(of: rendition, qualifiers: []).data()
    }

    /// Reads the rendition under `key` for export, without encoding it yet.
    ///
    /// Decodes once, where ``isExportable(_:)`` and ``exportFileExtension(of:)`` each decode again.
    ///
    /// - Throws: ``RenditionContent/ExportError/unsupported`` when there's no rendition under `key`, or ``isExportable(_:)`` is false for it.
    public func pendingExport(of key: RenditionKey) throws(ExportError) -> PendingExport {
        try pendingExports(of: [key])[0].get()
    }

    /// Reads several renditions for export, without encoding them yet.
    ///
    /// Renditions sharing a name are told apart once for the whole group.
    ///
    /// - Returns: One result per key, in the order of `keys`, failing where ``pendingExport(of:)`` throws.
    public func pendingExports(of keys: [RenditionKey]) -> [Result<PendingExport, ExportError>] {
        let found = keys.map { renditions[$0] }

        var qualifiers: [RenditionKey: [String]] = [:]
        for (name, members) in Dictionary(grouping: found.compactMap { $0 }, by: \.name) {
            let values = exportQualifiers(of: members, among: renditions(named: name))
            for (member, value) in zip(members, values) {
                qualifiers[member.key] = value
            }
        }

        return found.map { rendition in
            guard let rendition else { return .failure(.unsupported) }

            return Result { () throws(ExportError) in
                try pendingExport(of: rendition, qualifiers: qualifiers[rendition.key] ?? [])
            }
        }
    }

    private func pendingExport(of rendition: Rendition, qualifiers: [String]) throws(ExportError) -> PendingExport {
        if let file = storedImageFile(of: rendition.key) {
            return PendingExport(
                source: .file(file.data),
                name: rendition.displayName,
                qualifiers: qualifiers,
                fileExtension: file.container.type.preferredFilenameExtension
            )
        }
        guard let content = try? content(of: rendition.key), content.isExportable else { throw .unsupported }

        var source = PendingExport.Source.content(content)
        if case .image(let image) = content {
            source = .image(image, rendition.payloadInfo.orientation)
        }

        return PendingExport(
            source: source,
            name: rendition.displayName,
            qualifiers: qualifiers,
            fileExtension: exportFileExtension(of: content, from: rendition)
        )
    }

    /// Writes the rendition under `key` to `url`, in the file format the catalog stores it as.
    ///
    /// - Throws: What ``exportData(of:)`` does, or ``RenditionContent/ExportError/failedToWrite(_:)``.
    public func export(_ key: RenditionKey, to url: URL) throws(ExportError) {
        let data = try exportData(of: key)

        do {
            try data.write(to: url)
        }
        catch {
            throw .failedToWrite(url)
        }
    }

    /// Names the file the rendition under `key` exports to.
    ///
    /// Renditions sharing a name are told apart by the key values that differ among them,
    /// as ``distinguishingValues(of:among:unset:locale:)-(Rendition,_,_,_)`` names them.
    /// Where leaving out an unset value would make two names alike, the unset values are written as `Any`.
    ///
    /// - Returns: The rendition's name and file extension, as in `Icon (2x, Dark).png`, or `Icon.png` when nothing else shares its name.
    ///   Empty when there's no rendition under `key`.
    public func exportFilename(of key: RenditionKey) -> String {
        guard let rendition = renditions[key] else { return "" }

        return Self.exportFilename(
            named: rendition.displayName,
            qualifiers: exportQualifiers(of: [rendition], among: renditions(named: rendition.name))[0],
            fileExtension: exportFileExtension(of: key)
        )
    }

    static func exportFilename(named name: String, qualifiers: [String], fileExtension: String?) -> String {
        var stem = name
        var suffix = fileExtension.map { ".\($0)" } ?? ""

        // A name already ending in its extension keeps it as written, after the qualifiers
        if !suffix.isEmpty, stem.lowercased().hasSuffix(suffix.lowercased()) {
            suffix = String(stem.suffix(suffix.count))
            stem.removeLast(suffix.count)
        }
        if !qualifiers.isEmpty {
            stem += " (\(qualifiers.joined(separator: ", ")))"
        }

        return (stem + suffix).replacingOccurrences(of: "/", with: "_")
    }

    // Values like {1, unset} and {unset, 1} both read as (1) once the unset one drops out
    private func exportQualifiers(of members: [Rendition], among family: [Rendition]) -> [[String]] {
        let plain = distinguishingValues(of: members, among: family)
        let uses = Dictionary(distinguishingValues(of: family, among: family).map { ($0, 1) }, uniquingKeysWith: +)
        guard plain.contains(where: { uses[$0, default: 0] > 1 }) else { return plain }

        let spelledOut = distinguishingValues(of: members, among: family, unset: "Any")

        return zip(plain, spelledOut).map { uses[$0, default: 0] > 1 ? $1 : $0 }
    }

    /// Exports the rendition under `key` into `directory`, without replacing anything there.
    ///
    /// - Parameters:
    ///   - key: The rendition to export.
    ///   - directory: Where to write.
    ///     A taken name gets the next free one, `Icon 1.png`, `Icon 2.png` and so on.
    ///   - filename: What to call it, defaulting to ``exportFilename(of:)``.
    ///
    /// - Returns: Where the file was written, which differs from `filename` after a collision.
    ///
    /// - Throws: What ``export(_:to:)`` does.
    @discardableResult
    public func export(
        _ key: RenditionKey,
        toDirectory directory: URL,
        named filename: String? = nil
    ) throws(ExportError) -> URL {
        guard let filename else { return try pendingExport(of: key).write(toDirectory: directory) }
        guard let rendition = renditions[key] else { throw .unsupported }

        return try pendingExport(of: rendition, qualifiers: []).write(toDirectory: directory, named: filename)
    }

    // A JPEG or HEIF record holds a whole image file, which is what the catalog stores
    private func storedImageFile(of key: RenditionKey) -> (data: Data, container: ImageContainer)? {
        guard let rendition = renditions[key],
              rendition.kind.isImageLike,
              ImageContainer(pixelFormat: rendition.payloadInfo.namedPixelFormat) != nil,
              let payload = record(of: key)?.rawData,
              let container = ImageContainer(file: payload)
                else { return nil }

        return (payload, container)
    }

}


// MARK: - Pending Export

extension Catalog {

    /// A rendition decoded for export.
    ///
    /// Its file can be encoded on any thread.
    public struct PendingExport: @unchecked Sendable {

        enum Source {
            case file(Data)
            case image(CGImage, Rendition.PayloadInfo.Orientation)
            case content(RenditionContent)
        }


        // MARK: -

        let source: Source
        let name: String
        let qualifiers: [String]

        /// The file extension the rendition exports with.
        public let fileExtension: String?

        /// The name of the file the rendition exports to, such as `Icon (2x, Dark).png`.
        ///
        /// See ``Catalog/exportFilename(of:)``.
        public var filename: String {
            Catalog.exportFilename(named: name, qualifiers: qualifiers, fileExtension: fileExtension)
        }

        /// Encodes the exported file.
        ///
        /// - Returns: The file's bytes.
        ///
        /// - Throws: ``RenditionContent/ExportError/unsupported`` for content with no file form,
        ///   or ``RenditionContent/ExportError/failedToEncode``.
        public func data() throws(ExportError) -> Data {
            switch source {
                case .file(let data): return data
                case .image(let image, let orientation): return try image.pngData(orientation: orientation)
                case .content(let content): return try content.exportData()
            }
        }

        /// Writes the export into `directory`.
        ///
        /// - Parameters:
        ///   - directory: Where to write.
        ///     A taken name gets the next free one, `Icon 1.png`, `Icon 2.png` and so on.
        ///   - filename: What to call it, defaulting to ``filename``.
        ///
        /// - Returns: Where the file was written.
        ///
        /// - Throws: What ``data()`` does, or ``RenditionContent/ExportError/failedToWrite(_:)``.
        @discardableResult
        public func write(toDirectory directory: URL, named filename: String? = nil) throws(ExportError) -> URL {
            let data = try data()
            let filename = filename ?? self.filename
            let stem = (filename as NSString).deletingPathExtension
            let ext = (filename as NSString).pathExtension

            var url = directory.appendingPathComponent(filename)
            var suffix = 0
            while FileManager.default.fileExists(atPath: url.path) {
                suffix += 1
                url = directory.appendingPathComponent(ext.isEmpty ? "\(stem) \(suffix)" : "\(stem) \(suffix).\(ext)")
            }

            do {
                try data.write(to: url)
            }
            catch {
                throw .failedToWrite(url)
            }

            return url
        }

    }

}
