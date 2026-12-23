import Foundation

/// A part of a model one of its records points at, as the catalog held it when it was resolved:
/// the key of the rendition that matched, and that rendition's decoded content.
public struct RenditionModelReference<Target: Hashable & Sendable>: Hashable, Sendable {

    /// The key of the matching rendition in this catalog, which carries attributes the stored reference leaves unset.
    public let key: RenditionKey

    /// The matching rendition's content.
    public let target: Target

    public init(key: RenditionKey, target: Target) {
        self.key = key
        self.target = target
    }

}
