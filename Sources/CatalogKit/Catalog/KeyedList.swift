/// A list that keeps its order and can also be looked up by key.
///
/// A catalog's renditions, assets and theme tables are each one.
///
/// ```swift
/// for rendition in catalog.renditions { … }
/// catalog.renditions[key]
/// ```
public struct KeyedList<Key: Hashable, Element>: RandomAccessCollection {

    private var elements: [Element]
    private var positions: [Key: Int]

    public var startIndex: Int { elements.startIndex }
    public var endIndex: Int { elements.endIndex }

    /// Every key, in the order of the elements.
    public var keys: [Key] {
        positions.sorted { $0.value < $1.value }.map(\.key)
    }


    // MARK: - Lifecycle

    init(_ elements: [Element], key: (Element) -> Key) {
        self.elements = elements

        var positions: [Key: Int] = [:]
        for (position, element) in elements.enumerated() {
            let key = key(element)
            guard positions[key] == nil else { continue }

            positions[key] = position
        }

        self.positions = positions
    }

    public subscript(position: Int) -> Element { elements[position] }

    /// Accesses the element filed under `key`.
    ///
    /// - Returns: Nil when there is none.
    public subscript(key: Key) -> Element? {
        positions[key].map { elements[$0] }
    }


    // MARK: - Editing

    mutating func set(_ element: Element, forKey key: Key) {
        if let position = positions[key] {
            elements[position] = element
        }
        else {
            positions[key] = elements.count
            elements.append(element)
        }
    }

    mutating func remove(_ key: Key) {
        guard let removed = positions.removeValue(forKey: key) else { return }

        elements.remove(at: removed)
        for (key, position) in positions where position > removed {
            positions[key] = position - 1
        }
    }

}

extension KeyedList: Sendable where Key: Sendable, Element: Sendable {}
