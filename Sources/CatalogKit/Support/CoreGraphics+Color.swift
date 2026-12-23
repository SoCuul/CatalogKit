import CoreGraphics

extension CGColorSpace {
    static let sRGBSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
}


extension CGColor {

    var sRGBComponents: (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat)? {
        guard let components = converted(to: .sRGBSpace, intent: .defaultIntent, options: nil)?.components,
              components.count >= 4
                else { return nil }

        return (components[0], components[1], components[2], components[3])
    }

    var sRGBBytes: (red: UInt32, green: UInt32, blue: UInt32, alpha: UInt32)? {
        guard let components = sRGBComponents else { return nil }

        func byte(_ value: CGFloat) -> UInt32 { UInt32(max(0, min(255, (value * 255).rounded()))) }
        return (byte(components.red), byte(components.green), byte(components.blue), byte(components.alpha))
    }

    /// This color as values rather than an object, or nil for a color with no components.
    public var serialized: SerializedCGColor? {
        guard let components else { return nil }

        return SerializedCGColor(components: components, colorSpaceName: colorSpace?.name as String?)
    }

    /// The color as a hex string, such as `#FF0000`, with an alpha byte after the others when it isn't opaque.
    ///
    /// An RGB color is written in its own space, so a Display P3 color gives its P3 values, and any other color is converted to sRGB first.
    /// Components outside 0...1, from an extended range space, are clamped.
    public var hexString: String {
        let isRGB = colorSpace?.model == .rgb && numberOfComponents == 4
        let rgba = isRGB ? components : converted(to: .sRGBSpace, intent: .defaultIntent, options: nil)?.components
        // In Float, as records store it, so a stored 0.9 (0.8999999761) still gives E6 rather than E5
        let bytes = (rgba ?? [0, 0, 0, 0]).map { Int((Float(max(0, min(1, $0))) * 255).rounded()) }

        let digits = bytes[3] == 255 ? bytes.prefix(3) : bytes.prefix(4)

        return "#" + digits.map { String(format: "%02X", $0) }.joined()
    }

    /// Creates a color from a hex string, such as `#ffffff` or `#ffffff00`.
    ///
    /// - Returns: Nil for a string that doesn't start with `#` or doesn't hold six or eight hex digits.
    public static func fromHex(_ hex: String) -> CGColor? {
        guard hex.hasPrefix("#") else { return nil }
        let digits = hex.dropFirst()
        guard digits.count == 6 || digits.count == 8,
              let value = UInt64(digits, radix: 16) else { return nil }

        let hasAlpha = digits.count == 8
        let r, g, b, a: CGFloat

        if hasAlpha {
            r = CGFloat((value >> 24) & 0xFF) / 255
            g = CGFloat((value >> 16) & 0xFF) / 255
            b = CGFloat((value >> 8) & 0xFF) / 255
            a = CGFloat(value & 0xFF) / 255
        }
        else {
            r = CGFloat((value >> 16) & 0xFF) / 255
            g = CGFloat((value >> 8) & 0xFF) / 255
            b = CGFloat(value & 0xFF) / 255
            a = 1
        }

        return CGColor(srgbRed: r, green: g, blue: b, alpha: a)
    }

}


// MARK: - Serialized

/// A `CGColor` written out as values, for a payload that outlives the object.
///
/// The components stay in their own space rather than converting to sRGB, so a Display P3 color comes back the color it was.
public struct SerializedCGColor: Codable, Sendable {

    /// The components in the color's own space, alpha last.
    public var components: [CGFloat]

    /// The color space's name, or nil for a space without one, such as an embedded ICC profile, which reads back as sRGB.
    public var colorSpaceName: String?

    public init(components: [CGFloat], colorSpaceName: String? = nil) {
        self.components = components
        self.colorSpaceName = colorSpaceName
    }

    /// The color again, or nil where the components don't fit the space.
    public var cgColor: CGColor? {
        let space = colorSpaceName.flatMap { CGColorSpace(name: $0 as CFString) } ?? .sRGBSpace

        // CGColor reads one component per channel plus alpha, however many it was handed
        guard components.count == space.numberOfComponents + 1 else { return nil }

        return CGColor(colorSpace: space, components: components)
    }
}


/// A `CGColor` property that codes itself, so the type holding it synthesizes `Codable` like any other.
@propertyWrapper
public struct CodableCGColor: Codable, Equatable, Sendable {

    /// The color, or nil, which codes as a null.
    public var wrappedValue: CGColor?

    public init(wrappedValue: CGColor?) {
        self.wrappedValue = wrappedValue
    }

    public init(from decoder: any Decoder) throws {
        wrappedValue = try decoder.singleValueContainer().decode(SerializedCGColor?.self)?.cgColor
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(wrappedValue?.serialized)
    }
}
