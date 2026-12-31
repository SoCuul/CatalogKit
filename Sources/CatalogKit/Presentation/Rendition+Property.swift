import Foundation

extension Rendition {

    /// What a rendition carries in its own right, as opposed to its key's attributes, for somewhere the two are listed together.
    public enum Property: String, CaseIterable, Hashable, Sendable, Describable {
        case name
        case kind
        case sizeOnDisk

        private static let byteCountFormatter: ByteCountFormatter = {
            let formatter = ByteCountFormatter()
            formatter.countStyle = .memory

            return formatter
        }()

        public var title: String {
            switch self {
                case .name: return "Name"
                case .kind: return "Type"
                case .sizeOnDisk: return "File Size"
            }
        }

        public var description: String {
            switch self {
                case .name: return "The name the asset is looked up by"
                case .kind: return "What kind of asset this is, an image's key further naming it an atlas sheet or an icon"
                case .sizeOnDisk: return "The disk space the rendition's content takes up"
            }
        }

        /// Formats this property of `rendition` for a user to read.
        ///
        /// Works the way ``RenditionKey/Attribute/displayValue(in:catalog:locale:)`` does for one of a key's.
        public func displayValue(in rendition: Rendition) -> String {
            switch self {
                case .name: return rendition.displayName
                case .kind: return rendition.kind.description
                case .sizeOnDisk: return Self.byteCountFormatter.string(fromByteCount: Int64(rendition.sizeOnDisk))
            }
        }
    }
}
