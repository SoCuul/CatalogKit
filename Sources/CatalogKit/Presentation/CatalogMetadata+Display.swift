extension DeploymentPlatform: CustomStringConvertible {

    public var description: String {
        switch self {
            case .macOS: "macOS"
            case .iOS: "iOS"
            case .macCatalyst: "Mac Catalyst"
            case .tvOS: "tvOS"
            case .watchOS: "watchOS"
            case .visionOS: "visionOS"
        }
    }

}


extension CatalogMetadata {

    /// The platform's user-facing name, e.g. `macOS` for `macosx`, or nil where none is recorded.
    ///
    /// A string that names no known platform comes back as recorded.
    public var platformName: String? {
        deploymentPlatform.isEmpty ? nil : platform?.description ?? deploymentPlatform
    }

    /// The platform and deployment target, e.g. `macOS 14.0`.
    public var platformTarget: String? {
        guard let name = platformName else { return nil }
        guard !deploymentPlatformVersion.isEmpty else { return name }

        return "\(name) \(deploymentPlatformVersion)"
    }

}
