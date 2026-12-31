import Foundation

extension Catalog {

    private static let propertiesByTitle = Dictionary(
        uniqueKeysWithValues: Rendition.Property.allCases.map { ($0.title, $0) }
    )
    private static let attributesByTitle = Dictionary(
        uniqueKeysWithValues: RenditionKey.Attribute.allCases.map { ($0.title, $0) }
    )

    /// Finds the value a filter compares for one of a rendition's fields, such as `Scale` or `File Size`.
    ///
    /// File Size is the byte count as a number, so it compares by size.
    /// Every other field is its display value,
    /// as ``Rendition/Property/displayValue(in:)`` and ``RenditionKey/Attribute/displayValue(in:catalog:locale:)`` give it.
    ///
    /// - Parameters:
    ///   - title: The field's ``Rendition/Property/title`` or ``RenditionKey/Attribute/title``.
    ///   - rendition: The rendition to read the field of.
    ///
    /// - Returns: Nil when `title` names no property or attribute.
    public func filterValue(ofFieldTitled title: String, in rendition: Rendition) -> Any? {
        if title == Rendition.Property.sizeOnDisk.title { return rendition.sizeOnDisk }

        if let property = Self.propertiesByTitle[title] { return property.displayValue(in: rendition) }

        return Self.attributesByTitle[title]?.displayValue(in: rendition.key, catalog: self)
    }

}
