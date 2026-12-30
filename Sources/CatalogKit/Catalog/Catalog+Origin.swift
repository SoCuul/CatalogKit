extension Catalog {

    /// The pipeline that wrote a catalog.
    ///
    /// It sets what ``RenditionKey/Element`` and ``RenditionKey/Part`` mean:
    /// a widget and its piece, or the asset type an asset catalog stores in them.
    public enum Origin: Hashable, Sendable, CustomStringConvertible {
        /// Written by `actool`.
        ///
        /// Element is pinned and Part is the asset-type tag.
        case assetCatalog

        /// Written by `distill`: AppKit or UIKit theme art, where Element and Part keep their widget meaning.
        case themeStore

        /// Written by `layerutil`: one layer stack and its layer images.
        case layeredRuntimeImage

        /// Written for ProKit, whose elements and parts are numbered per catalog.
        case proKit

        /// Neither the authoring strings nor the contents say what wrote it.
        case unknown

        public var description: String {
            switch self {
                case .assetCatalog: return "Asset Catalog"
                case .themeStore: return "Theme Store"
                case .layeredRuntimeImage: return "Layered Runtime Image"
                case .proKit: return "ProKit Theme Store"
                case .unknown: return "Unknown"
            }
        }
    }

    /// The pipeline that wrote this catalog, going by its header, metadata and contents.
    public var origin: Origin {
        let storage = header.version
        let tool = metadata?.authoringTool ?? ""

        if storage.contains("PROJECT:ProThemeDefinition") { return .proKit }
        if storage.contains("PROGRAM:distill") || storage.contains("ThemeEdit") { return .themeStore }
        if storage.contains("PROGRAM:layerutil") { return .layeredRuntimeImage }

        // actool's signature changes between Xcode releases, so go by what it writes instead
        if tool.contains("PROGRAM:CoreThemeDefinition") || hasNamedElements { return .assetCatalog }

        return .unknown
    }

    // ProKit numbers its own elements, so the same number means something else there
    private var hasNamedElements: Bool {
        !header.isProKit && renditions.contains { $0.key.element == .namedElement }
    }

}
