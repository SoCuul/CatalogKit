import Foundation

/// Why an edit to one rendition was refused.
///
/// Nothing is written when one is thrown.
public struct EditError: Error, Equatable, Sendable {

    public enum Reason: Equatable, Sendable {

        /// The rendition is no longer part of the catalog.
        case renditionNotFound

        /// This kind of content can't be written back.
        case unsupportedContent

        /// The rendition holds something that can be read but not rewritten, so writing the rest of it would discard that part.
        case partiallyModeledContent

        /// The color's `CGColor` has no components to write, which is what a pattern color is.
        case missingColorComponents

        /// The replacement data isn't a valid PDF or SVG document.
        case invalidVectorData

        /// A glyph stored in CoreUI's compact binary form can't be written back in that form on this macOS. See ``GlyphFormat/isWritable``.
        case binaryGlyphEncoderUnavailable

        /// The glyph has artwork the compact binary form can't hold, such as an arc or a view box that doesn't start at the origin.
        ///
        /// It can be stored as ``GlyphFormat/xml`` instead.
        case binaryGlyphLosesArtwork

        /// This macOS's CoreUI can't write everything the record holds.
        ///
        /// ``CoreUICompatibility`` names what's missing.
        case requiresNewerMacOS

        /// A packed member was moved or resized past the edge of the sheet it crops from.
        case frameOutsideSheet

        /// A sheet's new image is too small to hold one of the images packed into it.
        case sheetTooSmall

        /// An internal link was pointed at a key no rendition in the catalog holds.
        case linkTargetNotFound

        /// The codec produced nothing for content it claims to write.
        case failedToEncode

        /// Writing the record again would have changed pixels the edit never touched.
        case lossyReencode

        /// The catalog refused the record.
        case failedToWrite

        /// The catalog is read-only. See ``Catalog/isReadOnly``.
        case readOnlyCatalog

        /// The record can't hold one of the attributes it was given.
        case attributesNotStored

        /// The key sets an attribute this catalog's keys have no room for.
        case keyNotStorable

        /// The rendition's appearance is one this catalog already files under another name or identifier.
        case appearanceConflict

        /// The rendition's localization is one this catalog already files under another name or identifier.
        case localizationConflict

        /// No asset, theme color or theme font is filed under the name.
        case nameNotFound

        /// The name already belongs to another asset.
        case nameInUse

        /// The key's identifier already belongs to an asset of another name,
        /// which the rendition would be filed under instead of its own.
        case identifierInUse
    }

    /// The rendition the edit was for, or nil for an edit to a name or a theme table.
    public var key: RenditionKey?
    public var reason: Reason

    public init(_ key: RenditionKey?, _ reason: Reason) {
        self.key = key
        self.reason = reason
    }

    public init(_ reason: Reason) {
        self.init(nil, reason)
    }

}
