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

        /// No authoring string, or an unrecognized one.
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

    /// The pipeline that wrote this catalog, as its header and metadata record it.
    public var origin: Origin {
        let storage = header.version
        let tool = metadata?.authoringTool ?? ""

        if storage.contains("PROJECT:ProThemeDefinition") { return .proKit }
        if storage.contains("PROGRAM:distill") || storage.contains("ThemeEdit") { return .themeStore }
        if tool.contains("PROGRAM:CoreThemeDefinition")
            || storage.contains("AssetCatalog")
            || storage.contains("ImageCatalogTool")
        {
            return .assetCatalog
        }
        if storage.contains("PROGRAM:layerutil") { return .layeredRuntimeImage }

        return .unknown
    }

}
