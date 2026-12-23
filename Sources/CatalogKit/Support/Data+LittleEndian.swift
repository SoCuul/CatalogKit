import Foundation

extension Data {

    func readLE<T: FixedWidthInteger>(at offset: Int, as type: T.Type = T.self) -> T? {
        guard offset >= 0, offset + MemoryLayout<T>.size <= count else { return nil }

        return withUnsafeBytes {
            T(littleEndian: $0.loadUnaligned(fromByteOffset: offset, as: T.self))
        }
    }

    mutating func appendLE<T: FixedWidthInteger>(_ value: T) {
        Swift.withUnsafeBytes(of: value.littleEndian) { append(contentsOf: $0) }
    }

    mutating func replaceLE<T: FixedWidthInteger>(at offset: Int, with value: T) {
        Swift.withUnsafeBytes(of: value.littleEndian) {
            replaceSubrange(offset ..< offset + MemoryLayout<T>.size, with: $0)
        }
    }

}
