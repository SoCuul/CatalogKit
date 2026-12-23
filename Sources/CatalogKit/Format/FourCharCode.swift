import Foundation

extension String {
    var fourCC: UInt32 {
        precondition(utf8.count == 4, "A FourCC is exactly four bytes, got \(utf8.count) in \"\(self)\"")
        return utf8.reduce(0) { ($0 << 8) | UInt32($1) }
    }
}


extension UInt32 {
    var fourCC: String? {
        let bytes = withUnsafeBytes(of: bigEndian) { Array($0) }
        guard bytes.allSatisfy({ (0x20 ... 0x7E).contains($0) }) else { return nil }
        return String(bytes: bytes, encoding: .ascii)
    }
}
