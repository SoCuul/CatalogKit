import Foundation

/// A catalog's `CARHEADER`, with its strings, date and UUID decoded.
public struct CatalogHeader: Equatable, Sendable {

    /// The platform family a catalog's keys are laid out for.
    ///
    /// Only a catalog with no key format table of its own depends on it, where it and ``storageVersion`` choose a built-in layout.
    public enum KeySemantics: Hashable, Sendable, CustomStringConvertible {

        /// The layout of macOS system catalogs.
        case macOS

        /// The layout of iOS, Mac Catalyst, tvOS and watchOS catalogs.
        case embedded

        case visionOS

        /// An unrecognized value, kept as the number the header holds.
        case unknown(UInt32)

        /// Wraps the value a header stores, keeping an unrecognized one as ``unknown(_:)``.
        public init(rawValue: UInt32) {
            switch rawValue {
                case 1: self = .macOS
                case 2: self = .embedded
                case 4: self = .visionOS
                default: self = .unknown(rawValue)
            }
        }

        /// The value the header stores.
        public var rawValue: UInt32 {
            switch self {
                case .macOS: return 1
                case .embedded: return 2
                case .visionOS: return 4
                case .unknown(let value): return value
            }
        }

        public var description: String {
            switch self {
                case .macOS: return "macOS"
                case .embedded: return "Embedded"
                case .visionOS: return "visionOS"
                case .unknown(let value): return "Unknown (\(value))"
            }
        }
    }

    /// The working color space a catalog was authored in.
    public enum ColorSpace: Hashable, Sendable, CustomStringConvertible {
        case genericRGB
        case sRGB
        case displayP3

        /// Reads the value a header stores, where 0 is generic RGB, 3 is Display P3 and anything else is sRGB.
        public init(rawValue: UInt32) {
            switch rawValue {
                case 0: self = .genericRGB
                case 3: self = .displayP3
                default: self = .sRGB
            }
        }

        public var description: String {
            switch self {
                case .genericRGB: return "Generic RGB"
                case .sRGB: return "sRGB"
                case .displayP3: return "Display P3"
            }
        }
    }


    // MARK: -

    public var isProKit: Bool

    /// Whether a big-endian Mac wrote the catalog's tables.
    public var isBigEndian: Bool

    /// The CoreUI version that compiled the catalog, a ProKit build in a ProKit one.
    public var frameworkVersion: UInt32

    /// The revision of the catalog's storage format, which dates the layout its keys follow.
    ///
    /// Catalogs Xcode builds today are version 17.
    public var storageVersion: UInt32

    /// When the catalog was last written, or nil for a header that holds no timestamp.
    public var timestamp: Date?

    public var renditionCount: UInt32

    /// The version string of the framework that wrote the catalog.
    ///
    /// For example, `@(#)PROGRAM:CoreUI  PROJECT:CoreUI-1010`.
    public var mainVersion: String

    /// The tool that built the catalog.
    ///
    /// For example, `Xcode 27.0 (27A266a) via AssetCatalogAgent-AssetRuntime`.
    public var version: String

    /// The catalog's UUID.
    ///
    /// Nil, like the other optional fields, when the header ends before it.
    public var uuid: UUID?

    /// A checksum of the source document the catalog was compiled from, used to skip a rebuild when it hasn't changed.
    public var associatedChecksum: UInt32?

    /// The schema version, where a ProKit catalog keeps its valid look.
    public var schemaVersion: UInt32?

    /// The stored number of the color space the catalog was authored in.
    ///
    /// For the named color space, see ``colorSpace``.
    public var colorSpaceID: UInt32?

    /// The platform family the catalog's keys are laid out for.
    public var keySemantics: KeySemantics?

    /// The look a ProKit catalog was built for, or nil for any other catalog or a value with no known look.
    public var validLook: RenditionKey.Look? {
        guard isProKit, let schemaVersion else { return nil }

        return RenditionKey.Look(rawValue: UInt16(truncatingIfNeeded: schemaVersion))
    }

    /// The color space the catalog was authored in, or nil for a header that holds none.
    ///
    /// Nothing reads it when drawing, since each rendition carries a color space of its own.
    public var colorSpace: ColorSpace? { colorSpaceID.map(ColorSpace.init(rawValue:)) }


    // MARK: - Lifecycle

    public init(
        isProKit: Bool = false,
        isBigEndian: Bool = false,
        frameworkVersion: UInt32,
        storageVersion: UInt32,
        timestamp: Date? = nil,
        renditionCount: UInt32,
        mainVersion: String,
        version: String,
        uuid: UUID? = nil,
        associatedChecksum: UInt32? = nil,
        schemaVersion: UInt32? = nil,
        colorSpaceID: UInt32? = nil,
        keySemantics: KeySemantics? = nil
    ) {
        self.isProKit = isProKit
        self.isBigEndian = isBigEndian
        self.frameworkVersion = frameworkVersion
        self.storageVersion = storageVersion
        self.timestamp = timestamp
        self.renditionCount = renditionCount
        self.mainVersion = mainVersion
        self.version = version
        self.uuid = uuid
        self.associatedChecksum = associatedChecksum
        self.schemaVersion = schemaVersion
        self.colorSpaceID = colorSpaceID
        self.keySemantics = keySemantics
    }

    init(_ layout: CarHeader, byteOrder: ByteOrder) {
        isProKit = layout.tag == CarHeader.proKitTag
        isBigEndian = byteOrder == .big
        frameworkVersion = layout.coreUIVersion
        storageVersion = layout.storageVersion
        timestamp = layout.storageTimestamp == 0 ? nil : Date(timeIntervalSince1970: TimeInterval(layout.storageTimestamp))
        renditionCount = layout.renditionCount
        mainVersion = layout.mainVersion.string
        version = layout.version.string
        uuid = layout.uuid.flatMap(Self.uuid)
        associatedChecksum = layout.associatedChecksum
        schemaVersion = layout.schemaVersion
        colorSpaceID = layout.colorSpaceID
        keySemantics = layout.keySemantics.map(KeySemantics.init(rawValue:))
    }

    private static func uuid(_ bytes: Data) -> UUID? {
        guard bytes.count == CarHeader.uuidLength else { return nil }

        return bytes.withUnsafeBytes { UUID(uuid: $0.loadUnaligned(as: uuid_t.self)) }
    }

}
