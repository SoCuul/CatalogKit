struct FormatError: Error, Equatable, Sendable {

    enum Reason: Equatable, Sendable {
        case truncated(needed: Int, available: Int)

        case invalid(String)
    }


    // MARK: -

    var structure: String?

    var offset: Int

    var reason: Reason


    // MARK: - Lifecycle

    init(structure: String? = nil, offset: Int, reason: Reason) {
        self.structure = structure
        self.offset = offset
        self.reason = reason
    }

}
