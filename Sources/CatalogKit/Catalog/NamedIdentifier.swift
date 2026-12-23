/// One row of a catalog's appearance or localization table: a name, and the number a key holds for it.
public struct NamedIdentifier: Hashable, Sendable {

    public var name: String
    public var identifier: UInt16

    public init(name: String, identifier: UInt16) {
        self.name = name
        self.identifier = identifier
    }

}
