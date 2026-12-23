import CoreGraphics
import Foundation

struct FacetEntry: Equatable {
    var key: [KeyToken]
    var hotSpot: CGPoint = .zero
}


enum StoreWrite: Equatable {
    case record(KeyTokens, Data?)
    case facet(String, FacetEntry?)
    case themeColor(ThemeColor.ID, ThemeColor?)
    case themeFont(String, ThemeFont?)
    case themeFontSize(String, ThemeFontSize?)
    case appearance(String, NamedIdentifier?)
    case localization(String, NamedIdentifier?)
    case renditionCount(UInt32)
    case globals(CatalogGlobals?)
}


protocol RecordStore: AnyObject {

    func record(forKey key: KeyTokens) -> Data?
    func facet(named name: String) -> FacetEntry?

    func apply(_ write: StoreWrite) -> Bool

}


extension WorkingCopy: RecordStore {

    func record(forKey key: KeyTokens) -> Data? {
        // Compacting replaces the storage these bytes are lent from
        storage.record(forKey: key)?.withUnsafeBytes { Data($0) }
    }

    func facet(named name: String) -> FacetEntry? {
        storage.facet(named: name).map { FacetEntry(key: $0.key, hotSpot: $0.hotSpot) }
    }

    func apply(_ write: StoreWrite) -> Bool {
        switch write {
            case .record(let key, let record?):
                return storage.setRecord(record, forKey: key)

            case .record(let key, nil):
                storage.removeRecord(forKey: key)

            case .facet(let name, let entry?):
                storage.setFacet(named: name, key: entry.key, hotSpot: entry.hotSpot)

            case .facet(let name, nil):
                return storage.removeFacet(named: name)

            case .themeColor(_, let color?):
                storage.setThemeColor(
                    BGRA(blue: color.blue, green: color.green, red: color.red, alpha: color.alpha),
                    named: color.name,
                    excludeFromFilter: color.isExcludedFromContrastFilter
                )

            case .themeColor(let id, nil):
                let key = ColorKey(look: id.look, name: PaddedString(id.name, length: ColorKey.nameLength))
                return removeRow(withKey: key.bytes(byteOrder: tables.byteOrder), fromTree: "COLORS")

            case .themeFont(_, let font?):
                storage.setThemeFont(
                    named: font.postScriptName,
                    baselineOffset: font.baselineOffset,
                    forSelector: font.selector
                )

            case .themeFont(let selector, nil):
                return removeRow(withKey: selectorKey(selector), fromTree: "FONTS")

            case .themeFontSize(_, let size?):
                storage.setThemeFontSize(size.pointSize, forSelector: size.selector)

            case .themeFontSize(let selector, nil):
                return removeRow(withKey: selectorKey(selector), fromTree: "FONTSIZES")

            case .appearance(_, let appearance?):
                storage.setIdentifier(appearance.identifier, forAppearance: appearance.name)

            case .appearance(let name, nil):
                return removeRow(withKey: Data(name.utf8), fromTree: "APPEARANCEKEYS")

            case .localization(_, let localization?):
                storage.setIdentifier(localization.identifier, forLocalization: localization.name)

            case .localization(let name, nil):
                return removeRow(withKey: Data(name.utf8), fromTree: "LOCALIZATIONKEYS")

            case .renditionCount(let count):
                storage.setRenditionCount(count)

            case .globals(let globals?):
                guard let archive = globals.archive else { return false }
                storage.setGlobals(archive)

            case .globals(nil):
                storage.setGlobals(Data())
                return emptyBlock(named: "CARGLOBALS")
        }

        return true
    }

    private func selectorKey(_ selector: String) -> Data {
        SelectorKey(name: PaddedString(selector, length: SelectorKey.nameLength)).bytes(byteOrder: tables.byteOrder)
    }

}


final class MemoryRecordStore: RecordStore {

    private(set) var records: [KeyTokens: Data]
    private(set) var facets: [String: FacetEntry]

    private(set) var tableWrites: [StoreWrite] = []

    init(records: [KeyTokens: Data] = [:], facets: [String: FacetEntry] = [:]) {
        self.records = records
        self.facets = facets
    }

    func record(forKey key: KeyTokens) -> Data? { records[key] }
    func facet(named name: String) -> FacetEntry? { facets[name] }

    func apply(_ write: StoreWrite) -> Bool {
        switch write {
            case .record(let key, let record):
                records[key] = record

            case .facet(let name, let entry):
                guard entry != nil || facets[name] != nil else { return false }

                facets[name] = entry

            default:
                tableWrites.append(write)
        }

        return true
    }

}
