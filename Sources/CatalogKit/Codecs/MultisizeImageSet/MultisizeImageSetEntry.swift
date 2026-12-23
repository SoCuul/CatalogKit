import CoreGraphics

/// One member of a multisize image set: which stored size sits at which index.
public struct MultisizeImageSetEntry: Hashable, Sendable {

    /// The entry's size in points.
    ///
    /// A member's pixels are this times its scale.
    public var size: CGSize

    /// The index the entry's members carry in their keys, as their `dimension2`.
    public var index: Int

    /// The entry's own idiom.
    ///
    /// Rarely set, and an entry carrying one can't be written back.
    public var rawIdiom: Int

    /// The entry's own idiom subtype, as rarely set as its idiom.
    public var subtype: Int

    /// The entry's own idiom and subtype together, or nil for a pair with no case.
    public var idiom: RenditionKey.Idiom? {
        RenditionKey.Idiom(rawIdiom: UInt16(truncatingIfNeeded: rawIdiom), rawSubtype: UInt16(truncatingIfNeeded: subtype))
    }

    public init(size: CGSize, index: Int, rawIdiom: Int = 0, subtype: Int = 0) {
        self.size = size
        self.index = index
        self.rawIdiom = rawIdiom
        self.subtype = subtype
    }

}
