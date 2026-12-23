import CoreGraphics

/// A decoded layer stack or layer group: what its record stores, and nothing looked up.
///
/// The catalog gives what the layers land on, the images baked beside the stack, and the stack drawn as one image:
/// ``Catalog/targets(of:in:)``, ``Catalog/bakedImages(of:)`` and ``Catalog/compositeImage(of:renderPixelSize:)``.
public struct RenditionLayerStack: Hashable, Sendable {

    /// The stack's layers, bottom-to-top.
    public var layers: [RenditionLayerReference]

    public var kind: Kind

    /// The canvas the layers lay out in, in points.
    ///
    /// An icon group's is its icon's.
    public var size: CGSize

    /// Whether this is an Icon Composer layered icon rather than a parallax stack.
    public var isLayeredIcon: Bool {
        switch kind {
            case .iconStack, .iconGroup: return true
            case .stack, .solidStack: return false
            case .group: return layers.contains(where: \.hasIconMaterial)
        }
    }


    // MARK: - Lifecycle

    public init(layers: [RenditionLayerReference], kind: Kind, size: CGSize) {
        self.layers = layers
        self.kind = kind
        self.size = size
    }

}


// MARK: - Kind

extension RenditionLayerStack {

    /// The kinds of layer stack a catalog stores.
    public enum Kind: Hashable, Sendable, CustomStringConvertible {

        /// A plain parallax stack, the tvOS and watchOS `.imagestack`.
        case stack

        /// A visionOS `.solidimagestack`, whose layers each carry a signed distance field and its gradient beside the artwork.
        ///
        /// Keeps a flattened composite but no radiosity image.
        case solidStack

        /// A macOS 26 layered icon, one stack per appearance.
        case iconStack

        /// One group inside a layered icon, filed under `<icon>/<group>`.
        case iconGroup

        /// A general-purpose layer group.
        case group

        init(layout: CSILayout?, isGroup: Bool) {
            self = switch layout {
                case .layerStack: .stack
                case .solidLayerStack: .solidStack
                case .iconLayerStack: .iconStack
                case .iconLayerGroup: .iconGroup
                default: isGroup ? .group : .stack
            }
        }

        public var description: String {
            switch self {
                case .stack: return "Layer Stack"
                case .solidStack: return "Solid Layer Stack"
                case .iconStack: return "Layered Icon"
                case .iconGroup: return "Icon Layer Group"
                case .group: return "Layer Group"
            }
        }
    }

}
