import CBom
import Foundation

final class BOMStore {

    private static let legacyTreeHeaderLength = 21

    let url: URL

    let variableNames: [String]

    private let storage: BOMStorageRef
    private let isWritable: Bool

    // The only trees Bom gets to open
    private let safeTreeNames: Set<String>


    // MARK: - Lifecycle

    init(url: URL, forWriting: Bool = false) throws(FormatError) {
        let validator = try BOMTreeValidator(url: url)

        guard let storage = BOMStorageOpen(url.path, forWriting) else {
            throw FormatError(structure: "BOMHeader", offset: 0, reason: .invalid("Bom.framework can't open the file"))
        }

        self.url = url
        self.variableNames = validator.variableNames
        self.storage = storage
        self.isWritable = forWriting
        self.safeTreeNames = validator.safeTreeNames
    }

    deinit {
        BOMStorageFree(storage)
    }


    // MARK: - Blocks

    func block(named name: String) -> Data? {
        let block = BOMStorageGetNamedBlock(storage, name)
        guard block != 0 else { return nil }

        var contents = Data(count: Int(BOMStorageSizeOfBlock(storage, block)))
        guard !contents.isEmpty else { return contents }

        let status = contents.withUnsafeMutableBytes { BOMStorageCopyFromBlock(storage, block, $0.baseAddress!) }

        return status == 0 ? contents : nil
    }

    private func treeHeader(named name: String) -> BOMTreeHeader? {
        guard let block = block(named: name) else { return nil }

        var reader = ByteReader(block, byteOrder: .big)
        guard let header = try? reader.read(BOMTreeHeader.self), header.magic == BOMTreeHeader.magic else { return nil }

        return header
    }


    // MARK: - Trees

    func tree(named name: String) -> BOMTree? {
        var tree = BOMTree()
        let isTree = forEachEntry(ofTree: name) { key, value in
            tree.entries.append(BOMTree.Entry(key: key, value: Data(value)))
        }

        return isTree ? tree : nil
    }

    func keys(ofTree name: String) -> [Data]? {
        var keys: [Data] = []
        let isTree = forEachEntry(ofTree: name) { key, _ in
            keys.append(key)
        }

        return isTree ? keys : nil
    }

    func value(forKey key: Data, inTree name: String) -> Data? {
        guard !key.isEmpty,
              safeTreeNames.contains(name),
              let tree = BOMTreeOpenWithName(storage, name, false)
                else { return nil }
        defer { BOMTreeFree(tree) }

        return key.withUnsafeBytes { bytes -> Data? in
            var size = 0
            guard BOMTreeGetValueSize(tree, bytes.baseAddress!, key.count, &size) == 0,
                  let value = BOMTreeGetValue(tree, bytes.baseAddress!, key.count)
                    else { return nil }

            return Data(bytes: value, count: size)
        }
    }

    private func forEachEntry(
        ofTree name: String,
        _ body: (_ key: Data, _ value: UnsafeRawBufferPointer) -> Void
    ) -> Bool {
        guard safeTreeNames.contains(name),
              let header = treeHeader(named: name),
              let tree = BOMTreeOpenWithName(storage, name, false)
                else { return false }
        defer { BOMTreeFree(tree) }

        guard let iterator = BOMTreeIteratorNew(tree, nil, nil, nil) else { return true }
        defer { BOMTreeIteratorFree(iterator) }

        let hasNumericKeys = header.flags & 1 != 0
        while BOMTreeIteratorIsAtEnd(iterator) == 0 {
            let keyPointer = BOMTreeIteratorKey(iterator)
            let key: Data
            if hasNumericKeys {
                // The iterator hands a numeric key over as the pointer itself, with a size of zero
                let number = UInt32(truncatingIfNeeded: UInt(bitPattern: keyPointer))
                key = withUnsafeBytes(of: number.bigEndian) { Data($0) }
            }
            // Bom gives NULL for a block past EOF, which traps with a count
            else if UInt(bitPattern: keyPointer) == 0 {
                key = Data()
            }
            else {
                key = Data(bytes: keyPointer, count: Int(BOMTreeIteratorKeySize(iterator)))
            }

            let valuePointer = BOMTreeIteratorValue(iterator)
            let value: UnsafeRawBufferPointer
            if UInt(bitPattern: valuePointer) == 0 {
                value = UnsafeRawBufferPointer(start: nil, count: 0)
            }
            else {
                value = UnsafeRawBufferPointer(start: valuePointer, count: Int(BOMTreeIteratorValueSize(iterator)))
            }

            body(key, value)

            BOMTreeIteratorNext(iterator)
        }

        return true
    }


    // MARK: - Removing rows

    func removeValue(forKey key: Data, fromTree name: String) -> Bool {
        // Bom takes the row out of a read-only store's tree and only then fails the commit
        guard isWritable,
              !key.isEmpty,
              safeTreeNames.contains(name),
              let tree = BOMTreeOpenWithName(storage, name, true)
                else { return false }
        defer { BOMTreeFree(tree) }

        let status = key.withUnsafeBytes { BOMTreeRemoveValue(tree, $0.baseAddress!, key.count) }
        guard status == 0 else { return false }

        return BOMTreeCommit(tree) == 0
            && BOMStorageCommit(storage) == 0
            && BOMStorageCompact(storage) == 0
            && BOMStorageCommit(storage) == 0
    }


    func emptyBlock(named name: String) -> Bool {
        guard isWritable else { return false }

        let block = BOMStorageGetNamedBlock(storage, name)
        guard block != 0, BOMStorageSizeOfBlock(storage, block) != 0 else { return true }

        var nothing: UInt8 = 0
        guard BOMStorageCopyToBlock(storage, block, &nothing, 0) == 0 else { return false }

        return BOMStorageCommit(storage) == 0 && BOMStorageCompact(storage) == 0 && BOMStorageCommit(storage) == 0
    }


    // MARK: - Legacy tree headers

    func legacyTreeNames() -> [String] {
        variableNames.filter { name in
            block(named: name)?.count == Self.legacyTreeHeaderLength && treeHeader(named: name) != nil
        }
    }

    func upgradeLegacyTreeHeaders() -> Bool {
        let names = legacyTreeNames()
        guard !names.isEmpty else { return true }

        // CoreUI half-converts a legacy tree it writes to, and the next reader aborts on the result
        for name in names {
            guard var header = treeHeader(named: name) else { return false }
            header.keyLayout = BOMTreeHeader.KeyLayout(keySize: BOMTreeHeader.variableKeySize)

            let bytes = header.bytes(byteOrder: .big)
            let block = BOMStorageGetNamedBlock(storage, name)
            let status = bytes.withUnsafeBytes { BOMStorageCopyToBlock(storage, block, $0.baseAddress!, bytes.count) }
            guard status == 0 else { return false }
        }

        return BOMStorageCommit(storage) == 0 && BOMStorageCompact(storage) == 0 && BOMStorageCommit(storage) == 0
    }

}
