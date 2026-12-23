import CoreGraphics

/// A single color, optionally tied to a system color.
///
/// When ``systemColorName`` is set, CoreUI draws that system color and ``cgColor`` is only the fallback.
public struct RenditionColor {

    /// The color the record stores.
    public var cgColor: CGColor

    /// A system-defined dynamic color this one is tied to, such as `systemBlueColor`.
    public var systemColorName: String?

    /// Whether CoreUI draws the live system color in place of the stored one.
    ///
    /// The record's flag and name are separate fields, but CoreUI only writes them together.
    public var substituteWithSystemColor: Bool { systemColorName != nil }

    public init(_ cgColor: CGColor, systemColorName: String? = nil) {
        self.cgColor = cgColor
        self.systemColorName = systemColorName
    }

    /// Makes a copy with a different color, still tied to the same system color.
    public func replacingColor(_ cgColor: CGColor) -> RenditionColor {
        RenditionColor(cgColor, systemColorName: systemColorName)
    }

}


// MARK: - Codable

extension RenditionColor: Codable {

    private enum CodingKeys: String, CodingKey {
        case color, systemColorName
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        guard let color = try container.decode(SerializedCGColor.self, forKey: .color).cgColor else {
            throw DecodingError.dataCorruptedError(
                forKey: .color,
                in: container,
                debugDescription: "The components don't fit the color space"
            )
        }

        self.init(color, systemColorName: try container.decodeIfPresent(String.self, forKey: .systemColorName))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(cgColor.serialized, forKey: .color)
        try container.encodeIfPresent(systemColorName, forKey: .systemColorName)
    }

}
