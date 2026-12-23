/// The renditions a catalog files under one element rather than under a name, grouped by part.
///
/// This is how a theme catalog holds the art a framework draws its controls with.
///
/// ```swift
/// for group in catalog.elements[.pushButton]?.parts ?? [] {
///     print(group.part, group.renditions.count)
/// }
/// ```
public struct ElementGroup: Identifiable, Sendable {

    /// The renditions sharing one part of an element, in catalog order.
    public struct PartGroup: Identifiable, Sendable {

        /// The part as stored.
        ///
        /// See ``RenditionKey/Part`` for the ones CoreUI names.
        public var part: UInt16

        public var renditions: [Rendition]

        public var id: UInt16 { part }
    }


    // MARK: -

    /// The element as stored.
    ///
    /// See ``RenditionKey/Element`` for the ones CoreUI names.
    public var element: UInt16

    /// Each part the element has renditions for, in ascending order.
    public var parts: [PartGroup]

    public var id: UInt16 { element }

    /// Every rendition of the element, part by part.
    public var renditions: [Rendition] {
        var renditions: [Rendition] = []
        for group in parts {
            renditions += group.renditions
        }

        return renditions
    }

}


extension KeyedList where Key == UInt16, Element == ElementGroup {

    /// Accesses the group for one of the elements CoreUI names.
    ///
    /// A ProKit catalog numbers its elements its own way, so look those up by their raw value.
    public subscript(element: RenditionKey.Element) -> ElementGroup? {
        self[element.rawValue]
    }

}


// MARK: - Grouping

extension ElementGroup {

    static func groups(of renditions: [Rendition]) -> [ElementGroup] {
        var byElement: [UInt16: [UInt16: [Rendition]]] = [:]
        for rendition in renditions {
            byElement[rendition.key[.element], default: [:]][rendition.key[.part], default: []].append(rendition)
        }

        var groups: [ElementGroup] = []
        for element in byElement.keys.sorted() {
            let byPart = byElement[element] ?? [:]

            var parts: [PartGroup] = []
            for part in byPart.keys.sorted() {
                parts.append(PartGroup(part: part, renditions: byPart[part] ?? []))
            }

            groups.append(ElementGroup(element: element, parts: parts))
        }

        return groups
    }

}
