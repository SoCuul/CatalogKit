import Foundation

extension CatalogError: LocalizedError {

    public var errorDescription: String? {
        switch self {
            case .unableToOpen(let url):
                return "Unable to open \(url.lastPathComponent)."
            case .unableToSave(let url):
                return "Couldn't save changes to \(url.lastPathComponent)."
            case .noRendition:
                return "The rendition is no longer part of this catalog."
        }
    }
}


extension EditError: LocalizedError {

    public var errorDescription: String? {
        switch reason {
            case .renditionNotFound:
                return "The rendition is no longer part of this catalog."
            case .unsupportedContent:
                return "This kind of content can't be re-encoded."
            case .partiallyModeledContent:
                return "The rendition holds content that can't be rewritten, so editing the rest of it would discard that part."
            case .missingColorComponents:
                return "Couldn't read the color components to apply."
            case .invalidVectorData:
                return "The new data isn't a valid PDF or SVG document."
            case .binaryGlyphEncoderUnavailable:
                return "The symbol is stored in a compact binary form, and this version of macOS can't write that form back."
            case .binaryGlyphLosesArtwork:
                return "The symbol has artwork its compact binary form can't hold. Store it as XML instead."
            case .requiresNewerMacOS:
                return "Editing this rendition requires a newer version of macOS."
            case .frameOutsideSheet:
                return "That position and size would put the image outside the sheet it's packed into."
            case .sheetTooSmall:
                return "That image is too small to hold everything packed into the sheet."
            case .linkTargetNotFound:
                return "Nothing in this catalog matches the rendition the link was pointed at."
            case .failedToEncode:
                return "Couldn't encode the new content."
            case .lossyReencode:
                return "The edit would re-encode the image in a format that can't be reproduced exactly, so it wasn't applied."
            case .failedToWrite:
                return "Couldn't write the new content."
            case .readOnlyCatalog:
                return "The catalog is read-only, so it can be viewed but not changed."
            case .attributesNotStored:
                return "One of the values can't be stored for this rendition, so the change wasn't applied."
            case .keyNotStorable:
                return "This catalog's keys have no room for one of the attributes."
            case .appearanceConflict:
                return "The catalog already files that appearance under another name."
            case .localizationConflict:
                return "The catalog already files that localization under another name."
            case .nameNotFound:
                return "Nothing in this catalog has that name."
            case .nameInUse:
                return "That name already belongs to another asset."
            case .identifierInUse:
                return "That identifier already belongs to another asset."
        }
    }
}


extension AuthoringError: LocalizedError {

    public var errorDescription: String? {
        switch self {
            case .compilerUnavailable:
                return "Compiling requires Xcode, which couldn't be found."
            case .unknownPlatform:
                return "The catalog doesn't say which platform it was built for."
            case .compilationFailed(let reason):
                return "Xcode couldn't compile the asset: \(reason)"
            case .symbolNotFound:
                return "The compiled catalog holds no symbol."
            case .composedIconNotFound(let name):
                return "The catalog has no layered icon named \(name)."
            case .composedIconSlotMissing:
                return "The new icon packs a layer into an image atlas, but the current icon has no image to replace."
            case .symbolNotExportable(let name):
                return "\(name) has no artwork that can be read back out."
            case .failedToWriteFile(let url):
                return "Couldn't write \(url.lastPathComponent)."
            case .edit(let error):
                return error.errorDescription
        }
    }
}
