import Foundation

/// The `EXTENDED_METADATA` block: what the build tool recorded about how the catalog was made.
public struct CatalogMetadata: Equatable, Sendable {

    /// The platform the catalog was built for, in CoreUI's spelling, e.g. `macosx` or `ios`.
    public var deploymentPlatform: String

    /// The deployment target, e.g. `14.0`.
    public var deploymentPlatformVersion: String

    /// The tool that wrote the catalog and its version.
    public var authoringTool: String

    /// The arguments the catalog was thinned with, empty for one that wasn't.
    public var thinningArguments: String

    /// The platform the catalog was built for, or nil for one CoreUI doesn't know.
    public var platform: DeploymentPlatform? { DeploymentPlatform(string: deploymentPlatform) }

    public init(
        deploymentPlatform: String = "",
        deploymentPlatformVersion: String = "",
        authoringTool: String = "",
        thinningArguments: String = ""
    ) {
        self.deploymentPlatform = deploymentPlatform
        self.deploymentPlatformVersion = deploymentPlatformVersion
        self.authoringTool = authoringTool
        self.thinningArguments = thinningArguments
    }

    init(_ block: ExtendedMetadata) {
        deploymentPlatform = block.deploymentPlatform.string
        deploymentPlatformVersion = block.deploymentPlatformVersion.string
        authoringTool = block.authoringTool.string
        thinningArguments = block.thinningArguments.string
    }

}
