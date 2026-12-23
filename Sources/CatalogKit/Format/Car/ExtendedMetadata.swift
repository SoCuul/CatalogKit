struct ExtendedMetadata: BinaryLayout, Equatable, Sendable {

    // Unlike the other tags this one is `META` in file order, so it reads reversed
    static let tag = "ATEM".fourCC
    static let fieldLength = 256

    var tag: UInt32
    var thinningArguments: PaddedString
    var deploymentPlatformVersion: PaddedString
    var deploymentPlatform: PaddedString
    var authoringTool: PaddedString


    // MARK: - Lifecycle

    init(
        tag: UInt32 = ExtendedMetadata.tag,
        thinningArguments: PaddedString,
        deploymentPlatformVersion: PaddedString,
        deploymentPlatform: PaddedString,
        authoringTool: PaddedString
    ) {
        self.tag = tag
        self.thinningArguments = thinningArguments
        self.deploymentPlatformVersion = deploymentPlatformVersion
        self.deploymentPlatform = deploymentPlatform
        self.authoringTool = authoringTool
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        thinningArguments = try reader.read(length: Self.fieldLength)
        deploymentPlatformVersion = try reader.read(length: Self.fieldLength)
        deploymentPlatform = try reader.read(length: Self.fieldLength)
        authoringTool = try reader.read(length: Self.fieldLength)
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(thinningArguments)
        writer.write(deploymentPlatformVersion)
        writer.write(deploymentPlatform)
        writer.write(authoringTool)
    }

}
