extension Rendition {

    /// The name as a user reads it, without the prefix and file extension a Core Animation archive's name carries.
    public var displayName: String {
        var displayName = name
        if displayName.hasPrefix("Mica: ") {
            displayName.removeFirst("Mica: ".count)
        }

        for suffix in [".caar", ".caml"] where displayName.hasSuffix(suffix) {
            displayName.removeLast(suffix.count)
            break
        }

        return displayName
    }

}
