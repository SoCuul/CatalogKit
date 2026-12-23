import CoreGraphics

extension Rendition {

    /// The editable, non-structural fields a record keeps in its header and info list.
    public struct Attributes: Hashable, Sendable {

        /// How opaque the asset draws, 0 to 1.
        ///
        /// Stored as a `Float`, so the value is rounded to one on assignment.
        public var opacity: Double = 1 {
            didSet { opacity = Double(Float(opacity)) }
        }

        /// The compositing mode.
        public var blendMode: BlendMode = .known(.normal)

        /// The payload's type identifier, or nil where the record names none.
        public var utiType: String?

        /// The real-world size the asset draws at, zero when it carries none.
        public var physicalSizeInMeters: CGSize = .zero {
            didSet {
                physicalSizeInMeters = CGSize(
                    width: Double(Float(physicalSizeInMeters.width)),
                    height: Double(Float(physicalSizeInMeters.height))
                )
            }
        }

        /// The rendition's property dictionary, in stored order.
        public var properties: [RenditionProperty] = []

        /// Where a recognition object sits in its reference frame, nil for any other kind.
        public var recognitionObjectTransformation: RecognitionObjectTransformation?

        /// The rects that cut the artwork up and the rects that annotate it.
        public var geometry = RenditionGeometry()

        var headerFlags = CSIHeader.Flags()

        /// How a template-capable asset is tinted when drawn.
        public var templateRenderingMode: TemplateRenderingMode {
            get { TemplateRenderingMode(rawValue: headerFlags.templateRenderingMode) ?? .automatic }
            set { headerFlags.templateRenderingMode = newValue.rawValue }
        }

        /// Whether the asset is excluded from the contrast filter ProKit draws its looks with.
        ///
        /// Not to be confused with the system's Increase Contrast setting.
        public var isExcludedFromContrastFilter: Bool {
            get { headerFlags.contains(.isExcludedFromContrastFilter) }
            set { set(.isExcludedFromContrastFilter, newValue) }
        }

        /// Whether the asset is for placement only, a placeholder a build tool may substitute later.
        public var isFPO: Bool {
            get { headerFlags.contains(.isFPO) }
            set { set(.isFPO, newValue) }
        }

        /// Whether the asset can be tinted when drawn.
        public var isTintable: Bool {
            get { headerFlags.contains(.isTintable) }
            set { set(.isTintable, newValue) }
        }

        /// Whether the asset can be flipped horizontally for right-to-left layout.
        public var isFlippable: Bool {
            get { headerFlags.contains(.isFlippable) }
            set { set(.isFlippable, newValue) }
        }

        /// Whether the asset is excluded from app thinning.
        public var optOutOfThinning: Bool {
            get { headerFlags.contains(.optOutOfThinning) }
            set { set(.optOutOfThinning, newValue) }
        }

        /// Whether the asset is kept only for archiving, not for on-device use.
        public var preserveForArchiveOnly: Bool {
            get { headerFlags.contains(.preserveForArchiveOnly) }
            set { set(.preserveForArchiveOnly, newValue) }
        }

        /// Whether the vector source is preserved alongside a rasterized copy.
        public var preservedVectorRepresentation: Bool {
            get { headerFlags.contains(.preservedVectorRepresentation) }
            set { set(.preservedVectorRepresentation, newValue) }
        }


        // MARK: - Lifecycle

        public init() {}

        init(_ record: CSIRecord) {
            self = record.attributes
        }

        private mutating func set(_ flag: CSIHeader.Flags, _ isOn: Bool) {
            if isOn {
                headerFlags.insert(flag)
            }
            else {
                headerFlags.remove(flag)
            }
        }
    }

}


// MARK: - TemplateRenderingMode

extension Rendition.Attributes {

    /// How a template-capable asset is tinted when drawn.
    public enum TemplateRenderingMode: UInt32, Hashable, CaseIterable, CustomStringConvertible, Sendable {

        /// Drawn as authored.
        case original = 0

        /// Drawn as a mask in the tint color.
        case template = 1

        /// Whichever the drawing context asks for.
        case automatic = 2

        public var description: String {
            switch self {
                case .original: return "Original"
                case .template: return "Template"
                case .automatic: return "Automatic"
            }
        }
    }

}
