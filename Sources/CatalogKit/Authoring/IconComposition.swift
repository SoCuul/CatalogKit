import Foundation

/// The `icon.json` at the root of an Icon Composer `.icon` bundle, representing the icon's design.
///
/// A property that can vary by appearance is a ``Specialized``.
/// A property left `nil` is left out of the file, and Icon Composer uses its default.
public struct IconComposition: Hashable, Sendable {

    /// An optional rendering feature an icon turns on.
    public enum Feature: String, Codable, Hashable, Sendable {
        case refractivity
        case specularLocation = "specular-location"
    }

    /// A set of layers that share one piece of glass, with the material, lighting and shadow it's drawn with.
    public struct Group: Hashable, Sendable {
        public var name: String?
        /// The group's layers, front to back.
        public var layers: [Layer]
        public var hidden: Specialized<Bool>?
        public var opacity: Specialized<Double>?
        public var blendMode: Specialized<BlendMode>?
        public var blurMaterial: Specialized<BlurMaterial>?
        public var lighting: Specialized<Lighting>?
        public var position: Specialized<Position>?
        public var refractivity: Specialized<Refractivity>?
        public var shadow: Specialized<Shadow>?
        public var specular: Specialized<Specular>?
        public var translucency: Specialized<Translucency>?
        public var assetMirroring: Specialized<AssetMirroring>?

        public init(name: String? = nil, layers: [Layer]) {
            self.name = name
            self.layers = layers
        }
    }

    /// One image in a group, with how it's filled and blended.
    public struct Layer: Hashable, Sendable {
        public var name: String?
        /// The file's name in the bundle's `Assets` folder, extension included.
        public var imageName: Specialized<String>?
        public var hidden: Specialized<Bool>?
        public var opacity: Specialized<Double>?
        public var blendMode: Specialized<BlendMode>?
        public var fill: Specialized<Fill>?
        public var glass: Specialized<Bool>?
        public var position: Specialized<Position>?
        public var assetMirroring: Specialized<AssetMirroring>?

        public init(name: String? = nil, imageName: String) {
            self.name = name
            self.imageName = Specialized(imageName)
        }
    }


    // MARK: -

    /// The optional rendering features the icon turns on.
    public var features: [Feature]?
    /// The background behind every group.
    public var fill: Specialized<Fill>?
    /// The icon's groups, front to back.
    public var groups: [Group]
    public var supportedPlatforms: SupportedPlatforms?
    /// The locales the bundle has localized art for, each in `Assets/<locale>.lproj`.
    public var languages: [String]?
    /// Whether layers mirror for right-to-left languages unless a group or layer says otherwise.
    public var implicitAssetMirroring: Bool?

    public init(groups: [Group]) {
        self.groups = groups
    }


    // MARK: - Reading and Writing

    /// Reads the `icon.json` in `data`.
    ///
    /// - Throws: `DecodingError` when the file isn't a composition this model can read.
    public init(jsonData data: Data) throws {
        self = try JSONDecoder().decode(Self.self, from: data)
    }

    /// Encodes the composition as an `icon.json`, formatted the way Icon Composer writes it.
    public func jsonData() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]

        return try encoder.encode(self)
    }

}


// MARK: - Specialization

extension IconComposition {

    /// The appearances a value can be specialized for.
    public enum Appearance: String, Codable, Hashable, Sendable {
        case light
        case dark
        case tinted
    }

    /// One entry of a `-specializations` array: a value, and the appearance or idiom it's for.
    ///
    /// Neither set is the entry every other appearance falls back to.
    public struct Specialization<Value: Codable & Hashable & Sendable>: Codable, Hashable, Sendable {
        public var appearance: Appearance?
        public var idiom: String?
        public var value: Value

        public init(appearance: Appearance? = nil, idiom: String? = nil, value: Value) {
            self.appearance = appearance
            self.idiom = idiom
            self.value = value
        }
    }

    /// A property that can differ by appearance, stored as a plain key, a `-specializations` array beside it, or both.
    ///
    /// Icon Composer writes the plain key alone when every appearance agrees, and otherwise only the array,
    /// with the shared value as its entry without an appearance.
    public struct Specialized<Value: Codable & Hashable & Sendable>: Hashable, Sendable {
        /// The value under the plain key, or nil when only the array is written.
        public var value: Value?

        /// The entries of the `-specializations` array, empty when the property doesn't vary.
        public var specializations: [Specialization<Value>]

        public init(_ value: Value) {
            self.value = value
            self.specializations = []
        }

        public init(specializations: [Specialization<Value>]) {
            self.value = nil
            self.specializations = specializations
        }

        /// Picks the value `appearance` draws with, ignoring idiom-specific entries.
        ///
        /// - Returns: The appearance's own entry, falling back to the entry with no appearance, then ``value``.
        public func resolved(for appearance: Appearance) -> Value? {
            let general = specializations.filter { $0.idiom == nil }

            return general.first { $0.appearance == appearance }?.value
                ?? general.first { $0.appearance == nil }?.value
                ?? value
        }
    }

}


// MARK: - Codable

extension IconComposition: Codable {

    private enum CodingKeys: String, CodingKey {
        case features
        case fill
        case fillSpecializations = "fill-specializations"
        case groups
        case supportedPlatforms = "supported-platforms"
        case languages
        case implicitAssetMirroring = "implicit-asset-mirroring"
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        features = try container.decodeIfPresent([Feature].self, forKey: .features)
        fill = try container.decodeSpecialized(.fill, .fillSpecializations)
        groups = try container.decode([Group].self, forKey: .groups)
        supportedPlatforms = try container.decodeIfPresent(SupportedPlatforms.self, forKey: .supportedPlatforms)
        languages = try container.decodeIfPresent([String].self, forKey: .languages)
        implicitAssetMirroring = try container.decodeIfPresent(Bool.self, forKey: .implicitAssetMirroring)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encodeIfPresent(features, forKey: .features)
        try container.encodeSpecialized(fill, .fill, .fillSpecializations)
        try container.encode(groups, forKey: .groups)
        try container.encodeIfPresent(supportedPlatforms, forKey: .supportedPlatforms)
        try container.encodeIfPresent(languages, forKey: .languages)
        try container.encodeIfPresent(implicitAssetMirroring, forKey: .implicitAssetMirroring)
    }

}


extension IconComposition.Group: Codable {

    private enum CodingKeys: String, CodingKey {
        case name
        case layers
        case hidden
        case hiddenSpecializations = "hidden-specializations"
        case opacity
        case opacitySpecializations = "opacity-specializations"
        case blendMode = "blend-mode"
        case blendModeSpecializations = "blend-mode-specializations"
        case blurMaterial = "blur-material"
        case blurMaterialSpecializations = "blur-material-specializations"
        case lighting
        case lightingSpecializations = "lighting-specializations"
        case position
        case positionSpecializations = "position-specializations"
        case refractivity
        case refractivitySpecializations = "refractivity-specializations"
        case shadow
        case shadowSpecializations = "shadow-specializations"
        case specular
        case specularSpecializations = "specular-specializations"
        case translucency
        case translucencySpecializations = "translucency-specializations"
        case assetMirroring = "asset-mirroring"
        case assetMirroringSpecializations = "asset-mirroring-specializations"
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        name = try container.decodeIfPresent(String.self, forKey: .name)
        layers = try container.decode([IconComposition.Layer].self, forKey: .layers)
        hidden = try container.decodeSpecialized(.hidden, .hiddenSpecializations)
        opacity = try container.decodeSpecialized(.opacity, .opacitySpecializations)
        blendMode = try container.decodeSpecialized(.blendMode, .blendModeSpecializations)
        blurMaterial = try container.decodeSpecialized(.blurMaterial, .blurMaterialSpecializations)
        lighting = try container.decodeSpecialized(.lighting, .lightingSpecializations)
        position = try container.decodeSpecialized(.position, .positionSpecializations)
        refractivity = try container.decodeSpecialized(.refractivity, .refractivitySpecializations)
        shadow = try container.decodeSpecialized(.shadow, .shadowSpecializations)
        specular = try container.decodeSpecialized(.specular, .specularSpecializations)
        translucency = try container.decodeSpecialized(.translucency, .translucencySpecializations)
        assetMirroring = try container.decodeSpecialized(.assetMirroring, .assetMirroringSpecializations)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encodeIfPresent(name, forKey: .name)
        try container.encode(layers, forKey: .layers)
        try container.encodeSpecialized(hidden, .hidden, .hiddenSpecializations)
        try container.encodeSpecialized(opacity, .opacity, .opacitySpecializations)
        try container.encodeSpecialized(blendMode, .blendMode, .blendModeSpecializations)
        try container.encodeSpecialized(blurMaterial, .blurMaterial, .blurMaterialSpecializations)
        try container.encodeSpecialized(lighting, .lighting, .lightingSpecializations)
        try container.encodeSpecialized(position, .position, .positionSpecializations)
        try container.encodeSpecialized(refractivity, .refractivity, .refractivitySpecializations)
        try container.encodeSpecialized(shadow, .shadow, .shadowSpecializations)
        try container.encodeSpecialized(specular, .specular, .specularSpecializations)
        try container.encodeSpecialized(translucency, .translucency, .translucencySpecializations)
        try container.encodeSpecialized(assetMirroring, .assetMirroring, .assetMirroringSpecializations)
    }

}


extension IconComposition.Layer: Codable {

    private enum CodingKeys: String, CodingKey {
        case name
        case imageName = "image-name"
        case imageNameSpecializations = "image-name-specializations"
        case hidden
        case hiddenSpecializations = "hidden-specializations"
        case opacity
        case opacitySpecializations = "opacity-specializations"
        case blendMode = "blend-mode"
        case blendModeSpecializations = "blend-mode-specializations"
        case fill
        case fillSpecializations = "fill-specializations"
        case glass
        case glassSpecializations = "glass-specializations"
        case position
        case positionSpecializations = "position-specializations"
        case assetMirroring = "asset-mirroring"
        case assetMirroringSpecializations = "asset-mirroring-specializations"
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        name = try container.decodeIfPresent(String.self, forKey: .name)
        imageName = try container.decodeSpecialized(.imageName, .imageNameSpecializations)
        hidden = try container.decodeSpecialized(.hidden, .hiddenSpecializations)
        opacity = try container.decodeSpecialized(.opacity, .opacitySpecializations)
        blendMode = try container.decodeSpecialized(.blendMode, .blendModeSpecializations)
        fill = try container.decodeSpecialized(.fill, .fillSpecializations)
        glass = try container.decodeSpecialized(.glass, .glassSpecializations)
        position = try container.decodeSpecialized(.position, .positionSpecializations)
        assetMirroring = try container.decodeSpecialized(.assetMirroring, .assetMirroringSpecializations)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encodeIfPresent(name, forKey: .name)
        try container.encodeSpecialized(imageName, .imageName, .imageNameSpecializations)
        try container.encodeSpecialized(hidden, .hidden, .hiddenSpecializations)
        try container.encodeSpecialized(opacity, .opacity, .opacitySpecializations)
        try container.encodeSpecialized(blendMode, .blendMode, .blendModeSpecializations)
        try container.encodeSpecialized(fill, .fill, .fillSpecializations)
        try container.encodeSpecialized(glass, .glass, .glassSpecializations)
        try container.encodeSpecialized(position, .position, .positionSpecializations)
        try container.encodeSpecialized(assetMirroring, .assetMirroring, .assetMirroringSpecializations)
    }

}


private extension KeyedDecodingContainer {

    func decodeSpecialized<Value>(
        _ key: Key,
        _ specializationsKey: Key
    ) throws -> IconComposition.Specialized<Value>? {
        // decodeIfPresent would read a null blur material as missing
        let value = contains(key) ? try decode(Value.self, forKey: key) : nil
        let specializations = try decodeIfPresent(
            [IconComposition.Specialization<Value>].self,
            forKey: specializationsKey
        )
        guard value != nil || specializations != nil else { return nil }

        var specialized = IconComposition.Specialized<Value>(specializations: specializations ?? [])
        specialized.value = value

        return specialized
    }

}


private extension KeyedEncodingContainer {

    mutating func encodeSpecialized<Value>(
        _ specialized: IconComposition.Specialized<Value>?,
        _ key: Key,
        _ specializationsKey: Key
    ) throws {
        guard let specialized else { return }

        try encodeIfPresent(specialized.value, forKey: key)
        if !specialized.specializations.isEmpty {
            try encode(specialized.specializations, forKey: specializationsKey)
        }
    }

}
