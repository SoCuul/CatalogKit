import Foundation

// Reads the file itself, since Bom aborts on a tree's bad count and never returns from a cycle
struct BOMTreeValidator {

    // 1 MB, the most a tree can claim for the page Bom allocates each time it opens one
    private static let maxPageSize: UInt32 = 1 << 20

    // Bom.framework has no call that lists the variables
    let variableNames: [String]

    // The trees whose every page and value block is in the file
    let safeTreeNames: Set<String>


    // MARK: - Lifecycle

    init(url: URL) throws(FormatError) {
        guard let file = try? Data(contentsOf: url, options: .mappedIfSafe) else {
            throw FormatError(structure: "BOMHeader", offset: 0, reason: .invalid("The file can't be read"))
        }

        let reader = ByteReader(file, byteOrder: .big)
        var headerReader = reader
        let header = try headerReader.read(BOMHeader.self)

        guard header.magic == BOMHeader.magic else {
            throw FormatError(structure: "BOMHeader", offset: 0, reason: .invalid("The file doesn't start with BOMStore"))
        }

        var indexReader = try reader.reader(at: Int(header.indexOffset), length: Int(header.indexLength))
        let blocks = try indexReader.read(BOMBlockIndex.self).ranges

        var tableReader = try reader.reader(at: Int(header.variablesOffset), length: Int(header.variablesLength))
        let variables = try tableReader.read(BOMVariables.self).variables

        var safe: Set<String> = []
        for variable in variables where Self.isValidTree(headerBlock: variable.blockIndex, blocks: blocks, in: file) {
            safe.insert(variable.name.string)
        }

        self.variableNames = variables.map(\.name.string)
        self.safeTreeNames = safe
    }


    // MARK: - Validation

    private static func isValidTree(headerBlock: UInt32, blocks: [BOMBlockIndex.Range], in file: Data) -> Bool {
        guard let headerData = block(headerBlock, blocks: blocks, in: file) else { return false }

        var headerReader = ByteReader(headerData, byteOrder: .big)
        guard let header = try? headerReader.read(BOMTreeHeader.self),
              header.magic == BOMTreeHeader.magic,
              header.pageSize <= Self.maxPageSize
                else { return false }

        var visited: Set<UInt32> = []
        var budget = blocks.count
        var pages = [header.rootPage]

        while let page = pages.popLast() {
            if page == 0 { continue }

            // A page seen twice is a cycle, and a tree can't have more pages than the file has blocks
            guard budget > 0, visited.insert(page).inserted else { return false }
            budget -= 1

            guard let data = block(page, blocks: blocks, in: file),
                  let node = try? BOMTreePage(bytes: data, byteOrder: .big)
                    else { return false }

            if node.isLeaf == 0 {
                pages.append(contentsOf: node.entries.map(\.block))
                if let lastChild = node.lastChild { pages.append(lastChild) }
            }
            else {
                // Only the value's block, since a numeric key is the number in `keyBlock`, not a block
                for entry in node.entries where block(entry.block, blocks: blocks, in: file) == nil {
                    return false
                }
            }
        }

        return true
    }

    private static func block(_ id: UInt32, blocks: [BOMBlockIndex.Range], in file: Data) -> Data? {
        guard id != 0, Int(id) < blocks.count else { return nil }

        let range = blocks[Int(id)]
        let offset = Int(range.offset)
        let length = Int(range.length)
        guard offset >= 0, length >= 0, offset <= file.count, length <= file.count - offset else { return nil }

        let start = file.startIndex + offset
        return file[start ..< start + length]
    }

}
