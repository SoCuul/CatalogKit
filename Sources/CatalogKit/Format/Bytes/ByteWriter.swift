import Foundation

struct ByteWriter {

    let byteOrder: ByteOrder

    private(set) var data = Data()


    // MARK: - Lifecycle

    init(byteOrder: ByteOrder = .little) {
        self.byteOrder = byteOrder
    }


    // MARK: - Writing

    mutating func write<T: FixedWidthInteger>(_ value: T) {
        switch byteOrder {
            case .little: withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
            case .big: withUnsafeBytes(of: value.bigEndian) { data.append(contentsOf: $0) }
        }
    }

    mutating func write(_ value: Float32) {
        write(value.bitPattern)
    }

    mutating func write(_ value: Float64) {
        write(value.bitPattern)
    }

    mutating func write<T: FixedWidthInteger>(_ values: [T]) {
        for value in values {
            write(value)
        }
    }

    mutating func write<T: BinaryLayout>(_ layouts: [T]) {
        for layout in layouts {
            write(layout)
        }
    }

    mutating func writeBytes(_ bytes: Data) {
        data.append(bytes)
    }

    mutating func write(_ string: PaddedString) {
        data.append(string.bytes)
    }

    mutating func writeZeros(_ count: Int) {
        data.append(contentsOf: repeatElement(0, count: count))
    }

    mutating func writeString(_ string: String, length: Int) {
        let bytes = string.utf8.prefix(length)

        data.append(contentsOf: bytes)
        data.append(contentsOf: repeatElement(0, count: length - bytes.count))
    }

    mutating func write<T: BinaryLayout>(_ layout: T) {
        layout.write(to: &self)
    }

}
