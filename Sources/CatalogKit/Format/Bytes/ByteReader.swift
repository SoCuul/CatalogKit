import Foundation

struct ByteReader {

    let byteOrder: ByteOrder

    private(set) var offset = 0

    private let data: Data

    private let origin: Int

    var remaining: Int { data.count - offset }
    var isAtEnd: Bool { remaining == 0 }


    // MARK: - Lifecycle

    init(_ data: Data, byteOrder: ByteOrder = .little) {
        self.init(data, byteOrder: byteOrder, origin: 0)
    }

    private init(_ data: Data, byteOrder: ByteOrder, origin: Int) {
        self.data = data
        self.byteOrder = byteOrder
        self.origin = origin
    }


    // MARK: - Reading

    mutating func read<T: FixedWidthInteger>(_ type: T.Type = T.self) throws(FormatError) -> T {
        let start = try advance(by: T.bitWidth / 8)
        let raw = data.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: start, as: T.self) }

        switch byteOrder {
            case .little: return T(littleEndian: raw)
            case .big: return T(bigEndian: raw)
        }
    }

    mutating func readFloat32() throws(FormatError) -> Float32 {
        Float32(bitPattern: try read(UInt32.self))
    }

    mutating func readFloat64() throws(FormatError) -> Float64 {
        Float64(bitPattern: try read(UInt64.self))
    }

    mutating func readArray<T: FixedWidthInteger>(
        of type: T.Type = T.self,
        count: Int
    ) throws(FormatError) -> [T] {
        try requireAvailable(count, each: T.bitWidth / 8)

        var values: [T] = []
        values.reserveCapacity(count)
        for _ in 0 ..< count {
            values.append(try read(T.self))
        }

        return values
    }

    mutating func readArray<T: BinaryLayout>(
        of type: T.Type = T.self,
        count: Int
    ) throws(FormatError) -> [T] {
        // A count read from the bytes can be anything, and no layout is smaller than a byte.
        try requireAvailable(count, each: 1)

        var values: [T] = []
        values.reserveCapacity(count)
        for _ in 0 ..< count {
            values.append(try read(T.self))
        }

        return values
    }

    mutating func readBytes(_ count: Int) throws(FormatError) -> Data {
        let start = try advance(by: count) + data.startIndex
        return Data(data[start ..< start + count])
    }

    mutating func readRemaining() -> Data {
        let start = data.startIndex + offset
        offset = data.count

        return Data(data[start...])
    }

    mutating func readString(length: Int) throws(FormatError) -> String {
        String(decoding: try readBytes(length).prefix { $0 != 0 }, as: UTF8.self)
    }

    mutating func read(_ type: PaddedString.Type = PaddedString.self, length: Int) throws(FormatError) -> PaddedString {
        PaddedString(bytes: try readBytes(length))
    }

    mutating func read<T: BinaryLayout>(_ type: T.Type = T.self) throws(FormatError) -> T {
        do {
            return try T(from: &self)
        }
        catch {
            var error = error
            error.structure = error.structure ?? String(describing: T.self)
            throw error
        }
    }


    // MARK: - Moving

    mutating func skip(_ count: Int) throws(FormatError) {
        _ = try advance(by: count)
    }

    mutating func subReader(length: Int) throws(FormatError) -> ByteReader {
        let start = try advance(by: length)
        return slice(from: start, length: length)
    }

    func reader(at offset: Int, length: Int) throws(FormatError) -> ByteReader {
        guard offset >= 0, length >= 0, offset <= data.count, length <= data.count - offset else {
            throw FormatError(
                offset: origin + offset,
                reason: .truncated(needed: length, available: max(data.count - max(offset, 0), 0))
            )
        }

        return slice(from: offset, length: length)
    }

    func invalid(_ message: String, at offset: Int? = nil) -> FormatError {
        FormatError(offset: origin + (offset ?? self.offset), reason: .invalid(message))
    }

    private func slice(from start: Int, length: Int) -> ByteReader {
        let lower = data.startIndex + start
        return ByteReader(data[lower ..< lower + length], byteOrder: byteOrder, origin: origin + start)
    }

    private func requireAvailable(_ count: Int, each size: Int) throws(FormatError) {
        guard count >= 0, count <= remaining / size else {
            throw FormatError(
                offset: origin + offset,
                reason: .truncated(needed: count.multipliedReportingOverflow(by: size).partialValue, available: remaining)
            )
        }
    }

    private mutating func advance(by count: Int) throws(FormatError) -> Int {
        guard count >= 0, count <= remaining else {
            throw FormatError(offset: origin + offset, reason: .truncated(needed: count, available: remaining))
        }

        defer { offset += count }
        return offset
    }

}
