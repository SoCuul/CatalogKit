import Foundation

extension Catalog {

    /// Names the key values that set a rendition apart from its siblings, such as `2x` and `Dark`.
    ///
    /// Only the attributes that differ somewhere among `siblings` are named, in the order ``RenditionKey/Attribute`` declares them.
    ///
    /// - Parameters:
    ///   - rendition: The rendition to describe.
    ///   - siblings: The renditions it is told apart from, usually every rendition with its name.
    ///   - unset: What to show for an attribute the rendition leaves unset, which is left out when nil.
    ///   - locale: The locale to name a localization's language in, which reads as its code when nil.
    ///
    /// - Returns: The ``RenditionKey/Attribute/displayValue(in:catalog:locale:)`` of each differing attribute the rendition sets,
    ///   or an empty array when every sibling shares the rendition's key.
    public func distinguishingValues(
        of rendition: Rendition,
        among siblings: [Rendition],
        unset: String? = nil,
        locale: Locale? = nil
    ) -> [String] {
        distinguishingValues(of: [rendition], among: siblings, unset: unset, locale: locale)[0]
    }

    /// Names the key values that set each of several renditions apart from their siblings.
    ///
    /// The attributes that differ among `siblings` are worked out once for the whole group.
    ///
    /// - Parameters:
    ///   - renditions: The renditions to describe, usually some or all of `siblings`.
    ///   - siblings: The renditions they are told apart from.
    ///   - unset: What to show for an attribute a rendition leaves unset, which is left out when nil.
    ///   - locale: The locale to name a localization's language in, which reads as its code when nil.
    ///
    /// - Returns: The values for each rendition, in the order of `renditions`.
    public func distinguishingValues(
        of renditions: [Rendition],
        among siblings: [Rendition],
        unset: String? = nil,
        locale: Locale? = nil
    ) -> [[String]] {
        let first = siblings.first?.key ?? RenditionKey()
        let differing = RenditionKey.Attribute.allCases.filter { attribute in
            siblings.contains { $0.key[attribute] != first[attribute] }
        }

        return renditions.map { rendition in
            differing.compactMap { attribute in
                let value = attribute.displayValue(in: rendition.key, catalog: self, locale: locale)

                return value.isEmpty ? unset : value
            }
        }
    }

}
