import Foundation

/// Why authored sources couldn't be compiled, taken into a catalog, or written back out of one.
public enum AuthoringError: Error, Equatable, Sendable {

    /// `actool` isn't there to run, which means Xcode isn't installed.
    case compilerUnavailable

    /// The catalog doesn't say which platform it was built for, or names one `actool` has no target for.
    case unknownPlatform

    /// `actool` refused the sources, for the reasons given.
    case compilationFailed(String)

    /// The compiled catalog holds no symbol.
    case symbolNotFound

    /// The catalog has no layered icon with the name.
    case composedIconNotFound(String)

    /// The compiled icon packs the rendition at this key into an atlas, and the icon it replaces has no image there to take the pixels.
    case composedIconSlotMissing(RenditionKey)

    /// None of the symbol's cells has artwork that can be read.
    case symbolNotExportable(String)

    case failedToWriteFile(URL)

    /// The catalog refused one of the edits, and none of them were made.
    case edit(EditError)

}
