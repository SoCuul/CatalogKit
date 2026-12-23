import AppKit
import Foundation
import UniformTypeIdentifiers

extension Rendition.Kind {

    /// Checks whether a rendition of this kind can take the file at `url` as its content, going by the filename extension alone.
    ///
    /// A bitmap takes any image file, a PDF or SVG rendition and a symbol take a file of their own format,
    /// a Mica archive takes a `.caar` file, and raw data and a recognition object take any file at all.
    /// Nothing is read from disk, so a file that passes can still fail to decode in ``Catalog/replacementContent(for:fromFile:)``.
    ///
    /// - Returns: False for a kind that isn't stored as a file, such as a color, a gradient or a layer stack.
    public func acceptsFile(at url: URL) -> Bool {
        let fileExtension = url.pathExtension.lowercased()

        switch self {
            case .pdf: return fileExtension == "pdf"
            case .svg, .vectorGlyph: return fileExtension == "svg"

            // A blob is just bytes and decoding picks the kind, so any file is accepted
            case .recognitionObject, .rawData: return true

            case .mica: return fileExtension == "caar"

            // An unregistered extension is still tried, and decoding settles it
            default:
                guard isImageLike else { return false }

                return UTType(filenameExtension: fileExtension)?.conforms(to: .image) ?? true
        }
    }

}


// MARK: - Replacement content

extension Catalog {

    /// Reads the file at `url` as content the rendition under `key` can be replaced with.
    ///
    /// The file is read as the rendition's own kind, so the result always fits ``Transaction/setContent(_:of:)``:
    ///
    /// ```swift
    /// guard let content = catalog.replacementContent(for: key, fromFile: url) else { return }
    ///
    /// try catalog.edit("Replace Content") { edit in
    ///     edit.setContent(content, of: key)
    /// }
    /// ```
    ///
    /// - Returns: Nil when there's no rendition under `key`, its kind doesn't accept the file,
    ///   or the file can't be read as that kind. See ``Rendition/Kind-swift.enum/acceptsFile(at:)``.
    public func replacementContent(for key: RenditionKey, fromFile url: URL) -> RenditionContent? {
        guard let rendition = renditions[key],
              rendition.kind.acceptsFile(at: url),
              let data = try? Data(contentsOf: url)
                else { return nil }

        return replacementContent(for: key, fromFileData: data, utiType: UTType(filenameExtension: url.pathExtension)?.identifier)
    }

    /// Names the type identifier a raw data rendition takes on when a file of `type` replaces its content.
    ///
    /// A file of the type the rendition exports as leaves the identifier alone, so exporting a rendition and storing the file again changes nothing.
    /// So does a type the system doesn't declare, which could only be recorded as a `dyn.` identifier.
    ///
    /// - Parameters:
    ///   - key: The raw data rendition being replaced.
    ///   - type: The replacement file's type, usually read from its filename extension. Eg: public.json
    ///
    /// - Returns: The identifier to store in ``Rendition/Attributes-swift.struct/utiType``, or nil when the rendition keeps the one it has.
    public func replacementUTIType(for key: RenditionKey, fromFileOfType type: UTType) -> String? {
        guard type.isDeclared,
              exportFileExtension(of: key).flatMap({ UTType(filenameExtension: $0) }) != type
                else { return nil }

        return type.identifier
    }

    /// Decodes the bytes of a file as content the rendition under `key` can be replaced with.
    ///
    /// What the rendition already stores carries over where a file doesn't hold it:
    /// a symbol keeps its ``GlyphFormat``, and a recognition object keeps everything but its data.
    ///
    /// - Parameters:
    ///   - key: The rendition to read the bytes for, whose kind decides how they're decoded.
    ///   - data: The whole file. Eg: a PNG for an image, an SVG document for a symbol
    ///   - utiType: The file's type identifier, which tells a Mica archive from other raw data. Eg: com.apple.coreanimation-archive
    ///
    /// - Returns: Nil when there's no rendition under `key`, its kind isn't stored as a file, or `data` can't be read as that kind.
    public func replacementContent(for key: RenditionKey, fromFileData data: Data, utiType: String? = nil) -> RenditionContent? {
        guard let rendition = renditions[key] else { return nil }

        switch rendition.kind {
            case .pdf:
                return .pdf(data)

            case .svg:
                return SVGDocument(data: data).map { .svg($0) }

            case .vectorGlyph:
                guard case .vectorGlyph(_, let format) = try? content(of: key) else { return nil }

                return SVGDocument(data: data).map { .vectorGlyph($0, format: format) }

            case .recognitionObject:
                guard case .recognitionObject(var object) = try? content(of: key) else { return nil }

                object.data = data
                return .recognitionObject(object)

            case .mica, .rawData:
                return RenditionContent(rawPayload: data, utiType: utiType)

            default:
                guard rendition.kind.isImageLike else { return nil }

                return NSImage(data: data)?
                    .cgImage(forProposedRect: nil, context: nil, hints: nil)
                    .map { .image($0) }
        }
    }

}
