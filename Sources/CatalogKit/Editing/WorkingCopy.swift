import Foundation

final class WorkingCopy {

    let url: URL

    private(set) var storage: MutableStorage
    private(set) var tables: TableReader


    // MARK: - Lifecycle

    init(copying source: URL, in directory: URL = FileManager.default.temporaryDirectory) throws(CatalogError) {
        let url = directory
            .appendingPathComponent("\(UUID().uuidString)-\(source.deletingPathExtension().lastPathComponent)")
            .appendingPathExtension("car")

        do {
            try FileManager.default.copyItem(at: source, to: url)
        }
        catch {
            throw CatalogError.unableToOpen(source)
        }

        guard Self.upgradeLegacyTrees(at: url), let handles = Self.open(url) else {
            try? FileManager.default.removeItem(at: url)
            throw CatalogError.unableToOpen(source)
        }

        self.url = url
        self.storage = handles.storage
        self.tables = handles.tables
    }

    deinit {
        try? FileManager.default.removeItem(at: url)
    }

    // Its own function, so the writable handle is closed before CoreUI opens the file
    private static func upgradeLegacyTrees(at url: URL) -> Bool {
        guard let store = try? BOMStore(url: url, forWriting: true) else { return false }

        return store.upgradeLegacyTreeHeaders()
    }

    private static func open(_ url: URL) -> (storage: MutableStorage, tables: TableReader)? {
        guard let storage = MutableStorage(url: url), let tables = try? TableReader(url: url) else { return nil }

        return (storage, tables)
    }


    // MARK: - Saving

    func compact() throws(CatalogError) {
        try compactAndReopen()

        // A rebuild rewrites an index that was already right, so it only runs when one is wrong
        guard !storage.hasValidBitmapIndex else { return }

        storage.rebuildBitmapIndex()
        try compactAndReopen()
    }

    func write(to destination: URL) throws(CatalogError) {
        try compact()
        try Self.copy(url, to: destination)
    }

    static func copy(_ source: URL, to destination: URL) throws(CatalogError) {
        do {
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }

            // A copied file keeps the source's dates and changes them again after copyItem returns
            try Data(contentsOf: source, options: .alwaysMapped).write(to: destination)
        }
        catch {
            throw CatalogError.unableToSave(destination)
        }
    }

    private func compactAndReopen() throws(CatalogError) {
        guard storage.compact(), let handles = Self.open(url) else {
            throw CatalogError.unableToSave(url)
        }

        storage = handles.storage
        tables = handles.tables
    }


    // MARK: - Writing past CoreUI

    func removeRow(withKey key: Data, fromTree name: String) -> Bool {
        // Bom commits the tree with the legacy header
        rewrite { $0.removeValue(forKey: key, fromTree: name) && $0.upgradeLegacyTreeHeaders() }
    }

    func emptyBlock(named name: String) -> Bool {
        // CoreUI never writes an empty `CARGLOBALS`, so setting one leaves the old block in place
        rewrite { $0.emptyBlock(named: name) }
    }

    private func rewrite(_ edit: (BOMStore) -> Bool) -> Bool {
        // CoreUI still holds the copy, so the edit lands on a second file that then takes its place
        guard (try? compact()) != nil else { return false }

        let edited = url.deletingLastPathComponent().appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: edited) }

        guard (try? FileManager.default.copyItem(at: url, to: edited)) != nil,
              Self.edit(edited, edit),
              (try? FileManager.default.replaceItemAt(url, withItemAt: edited)) != nil,
              let handles = Self.open(url)
                else { return false }

        storage = handles.storage
        tables = handles.tables
        return true
    }

    // Its own function, so the writable handle is closed before the file moves
    private static func edit(_ url: URL, _ edit: (BOMStore) -> Bool) -> Bool {
        guard let store = try? BOMStore(url: url, forWriting: true) else { return false }

        return edit(store)
    }

}
