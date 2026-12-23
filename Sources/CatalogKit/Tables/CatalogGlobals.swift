import Foundation

/// The catalog-wide drawing settings of a theme catalog: tinting, vibrancy, ambient light matching and the default blend mode.
///
/// Only the theme pipeline writes them, so an app's catalog has none.
/// ``values`` holds every flag and number, including unrecognized ones, so an edit carries those through.
///
/// ```swift
/// var globals = catalog.globals ?? CatalogGlobals()
/// globals.allowsVibrancy = true
/// try catalog.edit { $0.setGlobals(globals) }
/// ```
public struct CatalogGlobals: Hashable, Sendable {

    /// What one catalog-wide setting holds.
    public enum Value: Hashable, Sendable {
        case bool(Bool)
        case integer(Int64)
        case double(Double)
    }

    private enum Keys {
        static let allowsCustomTintColors = "allowsCustomTintColors"
        static let allowsSystemTintColors = "allowsSystemTintColors"
        static let allowsVibrancy = "allowsVibrancy"
        static let supportsBrightnessAdjustments = "supportsBrightnessAdjustments"
        static let supportsWhitePointAdjustments = "supportsWhitePointAdjustments"
        static let supportsMultipleAppearancesForEffects = "supportsMultipleAppearancesForEffects"
        static let defaultBlendMode = "defaultBlendMode"
    }

    // Entries that aren't numbers, kept as they were read so a write puts them back
    private struct Others: Hashable, @unchecked Sendable {
        let dictionary: NSDictionary

        static func == (lhs: Self, rhs: Self) -> Bool { lhs.dictionary.isEqual(rhs.dictionary) }
        func hash(into hasher: inout Hasher) { hasher.combine(dictionary.count) }
    }

    private static let archivedClasses = [NSDictionary.self, NSString.self, NSNumber.self, NSData.self]


    // MARK: -

    /// Every flag and number, by the name it's stored under.
    public var values: [String: Value]

    private var others: Others?

    public var allowsCustomTintColors: Bool {
        get { flag(Keys.allowsCustomTintColors) }
        set { values[Keys.allowsCustomTintColors] = .bool(newValue) }
    }

    public var allowsSystemTintColors: Bool {
        get { flag(Keys.allowsSystemTintColors) }
        set { values[Keys.allowsSystemTintColors] = .bool(newValue) }
    }

    public var allowsVibrancy: Bool {
        get { flag(Keys.allowsVibrancy) }
        set { values[Keys.allowsVibrancy] = .bool(newValue) }
    }

    /// Whether the artwork follows the display's ambient brightness matching.
    public var supportsBrightnessAdjustments: Bool {
        get { flag(Keys.supportsBrightnessAdjustments) }
        set { values[Keys.supportsBrightnessAdjustments] = .bool(newValue) }
    }

    /// Whether the artwork follows the display's ambient white point matching.
    public var supportsWhitePointAdjustments: Bool {
        get { flag(Keys.supportsWhitePointAdjustments) }
        set { values[Keys.supportsWhitePointAdjustments] = .bool(newValue) }
    }

    public var supportsMultipleAppearancesForEffects: Bool {
        get { flag(Keys.supportsMultipleAppearancesForEffects) }
        set { values[Keys.supportsMultipleAppearancesForEffects] = .bool(newValue) }
    }

    public var defaultBlendMode: Rendition.Attributes.BlendMode {
        get {
            guard case .integer(let mode) = values[Keys.defaultBlendMode] else { return .known(.normal) }

            return Rendition.Attributes.BlendMode(rawValue: Int32(truncatingIfNeeded: mode))
        }
        set { values[Keys.defaultBlendMode] = .integer(Int64(newValue.rawValue)) }
    }

    var archive: Data? {
        var dictionary = others?.dictionary as? [String: Any] ?? [:]
        for (key, value) in values {
            dictionary[key] = value.number
        }

        return try? NSKeyedArchiver.archivedData(withRootObject: dictionary, requiringSecureCoding: false)
    }


    // MARK: - Lifecycle

    public init(values: [String: Value] = [:]) {
        self.values = values
    }

    init?(archive: Data) {
        let object = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: Self.archivedClasses, from: archive)
        guard let dictionary = object as? [String: Any] else { return nil }

        var values: [String: Value] = [:]
        var others: [String: Any] = [:]
        for (key, object) in dictionary {
            if let number = object as? NSNumber {
                values[key] = Value(number)
            }
            else {
                others[key] = object
            }
        }

        self.values = values
        self.others = others.isEmpty ? nil : Others(dictionary: others as NSDictionary)
    }


    // MARK: - Reading

    private func flag(_ key: String) -> Bool {
        switch values[key] {
            case .bool(let flag): return flag
            case .integer(let number): return number != 0
            case .double(let number): return number != 0
            case nil: return false
        }
    }

}


// MARK: - Archiving

extension CatalogGlobals.Value {

    fileprivate init(_ number: NSNumber) {
        if CFGetTypeID(number) == CFBooleanGetTypeID() {
            self = .bool(number.boolValue)
        }
        else if CFNumberIsFloatType(number) {
            self = .double(number.doubleValue)
        }
        else {
            self = .integer(number.int64Value)
        }
    }

    fileprivate var number: NSNumber {
        switch self {
            case .bool(let flag): return NSNumber(value: flag)
            case .integer(let number): return NSNumber(value: number)
            case .double(let number): return NSNumber(value: number)
        }
    }

}
