import Foundation

/// One entry of a rendition's property dictionary, the `Properties` block `assetutil` prints.
///
/// The dictionary is just the set of these on the record,
/// so adding one to a rendition that had none and removing the last one are both ordinary edits.
///
/// ```swift
/// var attributes = rendition.attributes
/// attributes.properties.append(.init(key: "kCUIWindowFrameShapeCornerRadius", value: .integer(24)))
///
/// try catalog.edit("Change Properties") { edit in
///     edit.setAttributes(attributes, of: rendition.key)
/// }
/// ```
public struct RenditionProperty: Hashable, Sendable {

    /// What a property holds, numbered as the record stores it.
    ///
    /// A value of any other type is read back as nil by CoreUI,
    /// so ``unknown(type:bytes:)`` carries one through an edit rather than inventing a meaning for it.
    public enum Value: Hashable, Sendable {

        /// Text.
        case string(String)

        /// A whole number: a count, a corner radius, a flag.
        case integer(Int64)

        /// A floating-point number.
        case double(Double)

        /// Four sRGB components, 0 to 1.
        case color(red: Double, green: Double, blue: Double, alpha: Double)

        /// An unrecognized type code, kept exactly as found.
        case unknown(type: UInt32, bytes: Data)


        // MARK: -

        var typeCode: UInt32 {
            switch self {
                case .string: return 0
                case .integer: return 1
                case .double: return 2
                case .color: return 3
                case .unknown(let type, _): return type
            }
        }
    }


    // MARK: -

    /// The property's name, e.g. `kCUIWindowFrameShapeCornerRadius`.
    public var key: String

    /// What the property holds.
    public var value: Value

    public init(key: String, value: Value) {
        self.key = key
        self.value = value
    }

}


// MARK: - Record

extension RenditionProperty {

    init(_ chunk: PropertyChunk) {
        key = chunk.key.string
        value = Value(type: chunk.valueType, bytes: chunk.value)
    }

}


extension RenditionProperty.Value {

    init(type: UInt32, bytes: Data) {
        switch type {
            case 0:
                self = .string(PaddedString(bytes: bytes).string)

            case 1 where bytes.count == 8:
                self = .integer(Int64(bitPattern: bytes.readLE(at: 0) ?? 0))

            case 2 where bytes.count == 8:
                self = .double(Double(bitPattern: bytes.readLE(at: 0) ?? 0))

            case 3 where bytes.count == 32:
                let parts = (0 ..< 4).map { Double(bitPattern: bytes.readLE(at: $0 * 8) ?? 0) }
                self = .color(red: parts[0], green: parts[1], blue: parts[2], alpha: parts[3])

            default:
                self = .unknown(type: type, bytes: bytes)
        }
    }

    var bytes: Data {
        var bytes = Data()

        switch self {
            case .string(let text):
                bytes = PaddedString(text, length: PropertyChunk.bufferLength(for: text)).bytes

            case .integer(let number):
                bytes.appendLE(UInt64(bitPattern: number))

            case .double(let number):
                bytes.appendLE(number.bitPattern)

            case .color(let red, let green, let blue, let alpha):
                for part in [red, green, blue, alpha] { bytes.appendLE(part.bitPattern) }

            case .unknown(_, let raw):
                bytes = raw
        }

        return bytes
    }

}


extension PropertyChunk {

    init(_ property: RenditionProperty) {
        self.init(
            valueType: property.value.typeCode,
            // Only a color reads this, and 1 is the sRGB CoreUI demands of one
            colorSpace: property.value.typeCode == 3 ? 1 : 0,
            key: PaddedString(property.key, length: Self.bufferLength(for: property.key)),
            value: property.value.bytes
        )
    }

    static func bufferLength(for text: String) -> Int {
        3 * text.utf16.count + 1
    }

}
