/// The platform a catalog was built for, as CoreUI reads it from the catalog's metadata.
public enum DeploymentPlatform: Int, CaseIterable, Sendable {

    case macOS
    case iOS
    case macCatalyst
    case tvOS
    case watchOS
    case visionOS

    /// The platform `string` names, compared exactly as CoreUI does, or nil for a string it doesn't know, an empty one included.
    public init?(string: String) {
        switch string {
            case "macosx", "osx": self = .macOS
            case "ios", "iphoneos": self = .iOS
            case "macosx-ios": self = .macCatalyst
            case "atv": self = .tvOS
            case "watch": self = .watchOS
            case "vision", "xros": self = .visionOS
            default: return nil
        }
    }

}
