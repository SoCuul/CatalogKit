import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Sniffs the filename extension for an image file's bytes through ImageIO.
///
/// - Returns: An extension such as `png`, `jpeg`, `heic` or `webp`, or nil for data ImageIO doesn't read as an image.
public func imageExtension(for data: Data) -> String? {
    ImageContainer(file: data)?.type.preferredFilenameExtension
}


// MARK: - Content Export

extension RenditionContent {

    /// The ways an export can fail, short of the file system's own errors.
    public enum ExportError: LocalizedError {

        /// The content has no file form.
        case unsupported

        /// ImageIO or CoreSVG declined to serialize content that does.
        case failedToEncode

        /// The file system refused the file at this URL.
        case failedToWrite(URL)

        public var errorDescription: String? {
            switch self {
                case .unsupported:
                    return "This content can't be exported to a file."
                case .failedToEncode:
                    return "Couldn't encode the content for export."
                case .failedToWrite(let url):
                    return "Couldn't write “\(url.lastPathComponent)”."
            }
        }
    }


    // MARK: -

    /// The file extension the content exports with.
    ///
    /// Nil when the content has no file representation, or for a raw payload that isn't an image.
    public var exportFileExtension: String? {
        exportingCodec?.exportFileExtension(self)
    }

    /// Whether this content can be written to a file.
    public var isExportable: Bool {
        exportingCodec?.isExportable(self) ?? false
    }

    /// Writes this content to `url` in its native format: bitmaps as PNG, everything else as-is.
    ///
    /// - Throws: ``ExportError/unsupported`` for content with no file representation, or the file system's own error.
    public func export(to url: URL) throws {
        try exportData().write(to: url)
    }

    /// Encodes this content in its native format.
    ///
    /// - Returns: The bytes ``export(to:)`` writes.
    ///
    /// - Throws: ``ExportError/unsupported`` for content with no file representation.
    public func exportData() throws(ExportError) -> Data {
        guard let exportingCodec else { throw ExportError.unsupported }

        return try exportingCodec.exportData(self)
    }

    private var exportingCodec: (any RenditionCodecExport.Type)? {
        RenditionCodecRegistry.exportCodec(for: self)
    }

}


// MARK: - PNG

extension CGImage {

    /// Encodes this image as a PNG file, which is what every kind exporting pixels writes.
    ///
    /// - Parameter orientation: The EXIF orientation to tag the file with, left off for Normal and Not Applicable.
    ///
    /// - Returns: The file's bytes.
    ///
    /// - Throws: ``RenditionContent/ExportError/failedToEncode`` when ImageIO declines the image.
    public func pngData(orientation: Rendition.PayloadInfo.Orientation = .normal) throws(RenditionContent.ExportError) -> Data {
        let isTagged = orientation != .normal && orientation != .notApplicable
        let properties: [CFString: Any]? = isTagged ? [kCGImagePropertyOrientation: orientation.rawValue] : nil

        guard let data = fileData(as: .png, properties: properties) else {
            throw RenditionContent.ExportError.failedToEncode
        }

        return data
    }

}
