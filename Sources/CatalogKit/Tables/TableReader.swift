import Foundation

struct TableReader {

    let store: BOMStore

    let byteOrder: ByteOrder


    // MARK: - Lifecycle

    init(url: URL) throws(FormatError) {
        self.init(store: try BOMStore(url: url))
    }

    init(store: BOMStore) {
        self.store = store
        self.byteOrder = Self.byteOrder(ofHeader: store.block(named: "CARHEADER"))
    }

    private static func byteOrder(ofHeader header: Data?) -> ByteOrder {
        var reader = ByteReader(header ?? Data(), byteOrder: .big)
        guard let tag = try? reader.read(UInt32.self) else { return .little }

        return tag == CarHeader.coreUITag || tag == CarHeader.proKitTag ? .big : .little
    }


    // MARK: - Blocks

    func header() throws(FormatError) -> CatalogHeader? {
        guard let layout = try headerLayout() else { return nil }

        return CatalogHeader(layout, byteOrder: byteOrder)
    }

    func headerLayout() throws(FormatError) -> CarHeader? {
        try block("CARHEADER")
    }

    func extendedMetadata() throws(FormatError) -> ExtendedMetadata? {
        try block("EXTENDED_METADATA")
    }

    func globals() -> CatalogGlobals? {
        store.block(named: "CARGLOBALS").flatMap(CatalogGlobals.init(archive:))
    }

    func keyFormat() throws(FormatError) -> KeyFormat? {
        guard let format: KeyFormat = try block("KEYFORMAT") else { return nil }
        guard let workaround = try keyFormatWorkaround() else { return format }

        return format.applying(workaround)
    }

    func keyFormatWorkaround() throws(FormatError) -> KeyFormatWorkaround? {
        try block("KEYFORMATWORKAROUND")
    }

    private func block<Layout: BinaryLayout>(_ name: String) throws(FormatError) -> Layout? {
        guard let bytes = store.block(named: name) else { return nil }

        return try Layout(bytes: bytes, byteOrder: byteOrder)
    }


    // MARK: - Renditions

    func renditions(progress: ((_ completed: Int, _ total: Int) -> Void)? = nil) throws(FormatError) -> RenditionTable? {
        guard let tree = store.tree(named: "RENDITIONS") else { return nil }

        return try RenditionTable(tree, byteOrder: byteOrder, progress: progress)
    }

    func renditionKeys() throws(FormatError) -> [KeyTokens]? {
        guard let stored = store.keys(ofTree: "RENDITIONS") else { return nil }

        var keys: [KeyTokens] = []
        for key in stored {
            keys.append(try KeyTokens(bytes: key, byteOrder: byteOrder))
        }

        return keys
    }

    func facets() throws(FormatError) -> FacetTable? {
        guard let tree = store.tree(named: "FACETKEYS") else { return nil }

        return try FacetTable(tree, byteOrder: byteOrder)
    }

    func bitmapIndex() throws(FormatError) -> BitmapIndex? {
        guard let tree = store.tree(named: "BITMAPKEYS") else { return nil }

        return try BitmapIndex(tree, byteOrder: byteOrder)
    }


    // MARK: - Names

    func appearances() throws(FormatError) -> NameTable? {
        guard let tree = store.tree(named: "APPEARANCEKEYS") else { return nil }

        return try NameTable(tree, byteOrder: byteOrder)
    }

    func localizations() throws(FormatError) -> NameTable? {
        guard let tree = store.tree(named: "LOCALIZATIONKEYS") else { return nil }

        return try NameTable(tree, byteOrder: byteOrder)
    }


    // MARK: - Theme

    func themeColors() throws(FormatError) -> ThemeColorTable? {
        guard let tree = store.tree(named: "COLORS") else { return nil }

        return try ThemeColorTable(tree, byteOrder: byteOrder)
    }

    func themeFonts() throws(FormatError) -> ThemeFontTable? {
        guard let tree = store.tree(named: "FONTS") else { return nil }

        return try ThemeFontTable(tree, byteOrder: byteOrder)
    }

    func themeFontSizes() throws(FormatError) -> ThemeFontSizeTable? {
        guard let tree = store.tree(named: "FONTSIZES") else { return nil }

        return try ThemeFontSizeTable(tree, byteOrder: byteOrder)
    }


    // MARK: - ProKit

    func proKitTables() throws(FormatError) -> ProKitTables? {
        let elements = store.tree(named: "ELEMENT_INFO")
        let parts = store.tree(named: "PART_INFO")
        let glyphs = store.tree(named: "GLYPHS")
        let bezels = store.tree(named: "BEZELS")

        guard elements != nil || parts != nil || glyphs != nil || bezels != nil else { return nil }

        return ProKitTables(
            elements: try ProKitTables.nameRows(elements ?? BOMTree(), byteOrder: byteOrder),
            parts: try ProKitTables.nameRows(parts ?? BOMTree(), byteOrder: byteOrder),
            glyphs: try ProKitTables.zeroCodeRows(glyphs ?? BOMTree(), byteOrder: byteOrder),
            bezels: try ProKitTables.zeroCodeRows(bezels ?? BOMTree(), byteOrder: byteOrder)
        )
    }

}
