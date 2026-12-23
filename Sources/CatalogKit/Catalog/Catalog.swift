import CCoreUI
import CoreGraphics
import Foundation

/// A compiled asset catalog: its renditions, the assets and elements they are filed under, and its theme tables.
///
/// ```swift
/// let catalog = try Catalog(url: url)
///
/// catalog.assets["AppIcon"]?.renditions
/// catalog.elements[.pushButton]
/// catalog.renditions[key]
/// catalog.themeColors["controlAccentBlueColor"]
/// ```
///
/// Opening one reads every record's header and no pixels.
///
/// > Important: A catalog isn't thread-safe, so use each one from one thread at a time.
public final class Catalog {

    /// How far a catalog has loaded.
    ///
    /// Loading reads every rendition's record first, then decodes each one into a ``Rendition``.
    public enum LoadProgress: Sendable {
        case reading(Int, of: Int)
        case decoding(Int, of: Int)
    }

    struct Facet {
        var name: String
        var baseKey: RenditionKey
        var hotSpot: CGPoint

        var identifier: UInt16?
    }

    private struct Lists {
        var index: RenditionIndex?
        var assets: KeyedList<String, Asset>?
        var elements: KeyedList<UInt16, ElementGroup>?
    }


    // MARK: -

    static let progressInterval = 2048

    /// The file the catalog was read from, or last saved to.
    ///
    /// Assigning a new URL doesn't move the file, so only assign one after the file itself has moved.
    public var url: URL

    public internal(set) var header: CatalogHeader

    /// The catalog-wide drawing settings, or nil for any catalog but a theme's.
    public internal(set) var globals: CatalogGlobals?

    /// How the catalog was built, or nil for a catalog with no record of it.
    public private(set) var metadata: CatalogMetadata?

    /// The names a ProKit catalog gives its elements and parts, or nil for a catalog CoreUI wrote.
    public private(set) var proKitNames: ProKitNames?

    /// Which attributes this catalog's keys can hold.
    public let keyFormat: RenditionKey.Format

    /// Every record, in the order the catalog stores them.
    public internal(set) var renditions: KeyedList<RenditionKey, Rendition> {
        didSet { lists = Lists() }
    }

    public internal(set) var themeColors: KeyedList<ThemeColor.ID, ThemeColor>
    public internal(set) var themeFonts: KeyedList<String, ThemeFont>
    public internal(set) var themeFontSizes: KeyedList<String, ThemeFontSize>

    /// The catalog's named appearances.
    public internal(set) var appearances: [NamedIdentifier]

    /// The catalog's named localizations.
    public internal(set) var localizations: [NamedIdentifier]

    /// Whether the catalog has unsaved edits.
    public internal(set) var isDirty = false

    /// The undo manager edits register with, or nil for edits that can't be undone.
    public var undoManager: UndoManager?

    /// Called after every edit, undo and redo with what it changed.
    public var onChange: ((Changes) -> Void)?

    var facets: [Facet] {
        didSet { lists = Lists() }
    }

    var workingCopy: WorkingCopy?

    var hasUncompactedWrites = false

    // Each rebuilt on first ask after the renditions or names change, so an edit pays only for the ones it reads
    private var lists = Lists()

    // Both open on the first content request, and read the file as it is then
    private lazy var openedReader = try? TableReader(url: url)
    private lazy var openedCoreUI = CUICatalog.overBytes(at: url)

    /// Every name in the catalog's name table, with the renditions filed under it.
    public var assets: KeyedList<String, Asset> {
        if let assets = lists.assets { return assets }

        let fresh = KeyedList(Self.assets(facets, Array(renditions), keyFormat), key: \.name)
        lists.assets = fresh
        return fresh
    }

    /// The renditions no asset names, grouped by element and then part.
    public var elements: KeyedList<UInt16, ElementGroup> {
        if let elements = lists.elements { return elements }

        let fresh = KeyedList(ElementGroup.groups(of: renditions.filter { $0.assetName == nil }), key: \.element)
        lists.elements = fresh
        return fresh
    }

    /// Whether the catalog can't be edited.
    ///
    /// ProKit catalogs are always read-only.
    public var isReadOnly: Bool { keyFormat.isProKit }

    var reader: TableReader? { openedReader }

    var coreUI: (catalog: CUICatalog, themeStore: CUIStructuredThemeStore)? {
        if hasUncompactedWrites {
            try? compactWorkingCopy()
        }

        return openedCoreUI
    }

    private var index: RenditionIndex {
        if let index = lists.index { return index }

        let fresh = RenditionIndex(renditions)
        lists.index = fresh
        return fresh
    }

    /// Everything the catalog lists: its renditions, then each theme table's rows.
    public var items: [CatalogItem] {
        var items: [CatalogItem] = []
        items += renditions.map(CatalogItem.rendition)
        items += themeColors.map(CatalogItem.themeColor)
        items += themeFonts.map(CatalogItem.themeFont)
        items += themeFontSizes.map(CatalogItem.themeFontSize)

        return items
    }

    /// Looks up the item filed under `id`.
    ///
    /// - Returns: Nil when the catalog holds none.
    public func item(_ id: CatalogItem.ID) -> CatalogItem? {
        switch id {
            case .rendition(let key): return renditions[key].map(CatalogItem.rendition)
            case .themeColor(let id): return themeColors[id].map(CatalogItem.themeColor)
            case .themeFont(let selector): return themeFonts[selector].map(CatalogItem.themeFont)
            case .themeFontSize(let selector): return themeFontSizes[selector].map(CatalogItem.themeFontSize)
        }
    }


    // MARK: - Lifecycle

    /// Reads the catalog at `url`.
    ///
    /// - Parameters:
    ///   - url: A `.car` file.
    ///   - progress: Reports how far loading has got, on the calling thread.
    ///
    /// - Throws: ``CatalogError/unableToOpen(_:)`` when the file isn't a catalog, or one of its tables doesn't read.
    public init(url: URL, progress: ((LoadProgress) -> Void)? = nil) throws(CatalogError) {
        let tables: Tables
        do {
            tables = try Tables(TableReader(url: url), progress: progress)
        }
        catch {
            throw .unableToOpen(url)
        }

        guard let header = tables.header, let format = tables.format else {
            throw .unableToOpen(url)
        }

        self.url = url
        self.header = header
        self.globals = tables.globals
        self.metadata = tables.metadata
        self.proKitNames = tables.proKitNames
        self.keyFormat = format

        let facets = Self.facets(tables.facets, format)
        self.facets = facets
        self.renditions = KeyedList(Self.renditions(tables.renditions, format, facets, progress), key: \.key)

        self.themeColors = KeyedList(tables.themeColors.rows.map(ThemeColor.init), key: \.id)
        self.themeFonts = KeyedList(tables.themeFonts.rows.map(ThemeFont.init), key: \.selector)
        self.themeFontSizes = KeyedList(tables.themeFontSizes.rows.map(ThemeFontSize.init), key: \.selector)
        self.appearances = Self.names(tables.appearances)
        self.localizations = Self.names(tables.localizations)
    }


    // MARK: - Lookup

    /// Finds every rendition named `name`, whether by an asset or by its own record.
    public func renditions(named name: String) -> [Rendition] {
        renditions(at: index.keysByName[name] ?? [])
    }

    public func renditions(of kind: Rendition.Kind) -> [Rendition] {
        renditions(at: index.keysByKind[kind] ?? [])
    }

    /// Finds every rendition that points at `key`: a layer stack drawing it, a packed image cut from it, a link standing in for it.
    public func referrers(of key: RenditionKey) -> [Rendition] {
        renditions(at: index.referrers(of: key))
    }

    /// Looks up the appearance `key` is filed under, by the name this catalog gives its identifier.
    ///
    /// - Returns: Nil for an identifier the catalog doesn't name.
    public func appearance(of key: RenditionKey) -> RenditionKey.Appearance? {
        let identifier = key[.appearance]
        let name = appearances.first { $0.identifier == identifier }?.name

        return RenditionKey.Appearance(identifier: identifier, name: name)
    }

    // The index files a rendition by its name, kind and references, so a rewrite that keeps all three leaves it standing
    func setRendition(_ rendition: Rendition) {
        let index = renditions[rendition.key].flatMap { listed in
            listed.name == rendition.name && listed.kind == rendition.kind && listed.references == rendition.references
                ? lists.index
                : nil
        }

        renditions.set(rendition, forKey: rendition.key)
        lists.index = index
    }

    func compactWorkingCopy() throws(CatalogError) {
        guard let workingCopy else { return }

        try workingCopy.compact()
        hasUncompactedWrites = false
        openedCoreUI = CUICatalog.overBytes(at: workingCopy.url)
    }

    func renditions(withIdentifier identifier: UInt16) -> [Rendition] {
        renditions(at: index.keysByIdentifier[identifier] ?? [])
    }

    private func renditions(at keys: [RenditionKey]) -> [Rendition] {
        var found: [Rendition] = []
        for key in keys {
            guard let rendition = renditions[key] else { continue }

            found.append(rendition)
        }

        return found
    }

}


// MARK: - Reading

extension Catalog {

    private struct Tables {

        var header: CatalogHeader?
        var globals: CatalogGlobals?
        var metadata: CatalogMetadata?
        var proKitNames: ProKitNames?
        var format: RenditionKey.Format?
        var renditions: RenditionTable
        var facets: FacetTable
        var themeColors: ThemeColorTable
        var themeFonts: ThemeFontTable
        var themeFontSizes: ThemeFontSizeTable
        var appearances: NameTable
        var localizations: NameTable

        init(_ reader: TableReader, progress: ((LoadProgress) -> Void)?) throws(FormatError) {
            header = try reader.header()
            globals = reader.globals()
            metadata = try reader.extendedMetadata().map(CatalogMetadata.init)
            proKitNames = try reader.proKitTables().map(ProKitNames.init)
            renditions = try reader.renditions { progress?(.reading($0, of: $1)) } ?? RenditionTable()
            facets = try reader.facets() ?? FacetTable()
            themeColors = try reader.themeColors() ?? ThemeColorTable()
            themeFonts = try reader.themeFonts() ?? ThemeFontTable()
            themeFontSizes = try reader.themeFontSizes() ?? ThemeFontSizeTable()
            appearances = try reader.appearances() ?? NameTable()
            localizations = try reader.localizations() ?? NameTable()

            let stored = try reader.keyFormat()
            if header?.isProKit == true {
                format = RenditionKey.Format(proKit: stored, slotCount: renditions.rows.first?.key.values.count ?? 0)
            }
            else {
                format = stored.map(RenditionKey.Format.init)
            }
        }
    }

    static func facets(_ table: FacetTable, _ format: RenditionKey.Format) -> [Facet] {
        var facets: [Facet] = []
        for row in table.rows {
            facets.append(facet(
                named: row.name,
                baseKey: format.key(row.value.tokens),
                hotSpot: CGPoint(x: Int(row.value.hotSpotX), y: Int(row.value.hotSpotY)),
                format
            ))
        }

        return facets
    }

    static func facet(
        named name: String,
        baseKey: RenditionKey,
        hotSpot: CGPoint,
        _ format: RenditionKey.Format
    ) -> Facet {
        // A ProKit name is one its code draws by, and no key of its catalog carries it
        let identifier = format.isProKit || baseKey[.identifier] == 0 ? nil : baseKey[.identifier]

        return Facet(name: name, baseKey: baseKey, hotSpot: hotSpot, identifier: identifier)
    }

    static func assetNames(_ facets: [Facet]) -> [UInt16: String] {
        var namesByIdentifier: [UInt16: String] = [:]
        for facet in facets {
            guard let identifier = facet.identifier, namesByIdentifier[identifier] == nil else { continue }

            namesByIdentifier[identifier] = facet.name
        }

        return namesByIdentifier
    }

    private static func renditions(
        _ table: RenditionTable,
        _ format: RenditionKey.Format,
        _ facets: [Facet],
        _ progress: ((LoadProgress) -> Void)?
    ) -> [Rendition] {
        let namesByIdentifier = assetNames(facets)
        progress?(.decoding(0, of: table.rows.count))

        // A link's kind depends on what it points at, so every layout has to be known first
        var keys: [RenditionKey] = []
        var layouts: [RenditionKey: CSILayout] = [:]
        for row in table.rows {
            let key = format.key(row.key)
            keys.append(key)
            layouts[key] = CSILayout(rawValue: row.record.header.layout)
        }

        var renditions: [Rendition] = []
        for (index, (row, key)) in zip(table.rows, keys).enumerated() {
            if index.isMultiple(of: progressInterval) { progress?(.decoding(index, of: keys.count)) }

            let link = linkTarget(of: row.record, format)

            renditions.append(rendition(
                key,
                row.record,
                format,
                assetName: namesByIdentifier[key[.identifier]],
                linkTargetLayout: link.flatMap { layouts[$0] }
            ))
        }

        return renditions
    }

    static func rendition(
        _ key: RenditionKey,
        _ record: CSIRecord,
        _ format: RenditionKey.Format,
        assetName: String?,
        linkTargetLayout: CSILayout?
    ) -> Rendition {
        let context = Rendition.Kind.Context(isProKit: format.isProKit, linkTargetLayout: linkTargetLayout)

        return Rendition(
            key: key,
            assetName: assetName,
            sourceName: record.header.name.string,
            kind: Rendition.Kind(record: record, key: key, context: context),
            attributes: Rendition.Attributes(record),
            payloadInfo: Rendition.PayloadInfo(record),
            references: references(of: record, format),
            sizeOnDisk: record.byteCount
        )
    }

    static func linkTarget(of record: CSIRecord, _ format: RenditionKey.Format) -> RenditionKey? {
        for chunk in record.infoList.chunks {
            guard case .internalLink(let link) = chunk else { continue }

            return format.key(link.key.tokens)
        }

        return nil
    }

    private static func references(of record: CSIRecord, _ format: RenditionKey.Format) -> [RenditionKey] {
        var references = ModelCodec.references(of: record, format: format)
        for chunk in record.infoList.chunks {
            switch chunk {
                case .internalLink(let link):
                    references.append(format.key(link.key.tokens))

                case .layerReferences(let chunk):
                    for layer in chunk.layers {
                        references.append(format.key(layer.key.tokens))
                    }

                default:
                    break
            }
        }

        return references
    }

    private static func assets(
        _ facets: [Facet],
        _ renditions: [Rendition],
        _ format: RenditionKey.Format
    ) -> [Asset] {
        var membersByIdentifier: [UInt16: [Rendition]] = [:]
        for rendition in renditions where rendition.assetName != nil {
            membersByIdentifier[rendition.key[.identifier], default: []].append(rendition)
        }

        // What a layer stack draws is an asset of its own, told apart only by being pointed at
        var layerContent: Set<UInt16> = []
        for stack in renditions where stack.kind == .layerStack {
            for reference in stack.references {
                let identifier = reference[.identifier]
                let members = membersByIdentifier[identifier] ?? []
                guard members.contains(where: { $0.key.matches(reference: reference) }) else { continue }

                layerContent.insert(identifier)
            }
        }

        var assets: [Asset] = []
        for facet in facets {
            let members = facet.identifier.flatMap { membersByIdentifier[$0] } ?? []

            assets.append(Asset(
                name: facet.name,
                baseKey: facet.baseKey,
                hotSpot: facet.hotSpot,
                kind: Asset.Kind(
                    members: members,
                    baseKey: facet.baseKey,
                    isProKit: format.isProKit,
                    isLayerContent: facet.identifier.map(layerContent.contains) ?? false
                ),
                renditions: members
            ))
        }

        return assets
    }

    private static func names(_ table: NameTable) -> [NamedIdentifier] {
        table.rows.map { NamedIdentifier(name: $0.name, identifier: $0.value.identifier) }
    }

}
