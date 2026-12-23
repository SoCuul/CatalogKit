import Foundation

/// A scanned `.arobject`: ARKit's tracking data, plus the version word the payload opens with.
public struct RenditionRecognitionObject: Hashable, Sendable {

    /// The `.arobject` file's bytes.
    public var data: Data

    /// The format version of the tracking data, stored ahead of it in the payload.
    public var version: Int32

    public init(data: Data, version: Int32) {
        self.data = data
        self.version = version
    }

}
