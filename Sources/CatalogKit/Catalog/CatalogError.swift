import Foundation

/// Why a catalog couldn't be opened or saved, or a rendition read from it.
public enum CatalogError: Error, Equatable, Sendable {

    /// The file at the URL isn't a readable catalog, or can't be copied to be edited.
    case unableToOpen(URL)

    /// The working copy couldn't be compacted, reopened, or written to the URL.
    case unableToSave(URL)

    /// The catalog has no rendition under the key, or its record can no longer be read.
    case noRendition(RenditionKey)

}
