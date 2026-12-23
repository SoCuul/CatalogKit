import AppKit
import CCoreUI
import CIconRendering
import CoreGraphics
import Foundation

/// Draws a macOS 26 layered icon the way the system draws it, through IconRendering.
///
/// The catalog holds no faithful composite of a layered icon: its pixels exist only once IconRendering has run.
/// Every entry point returns nil where ``isAvailable`` is false.
public enum IconRenderer {

    /// How the icon's own colors are treated.
    public enum Mode: Hashable {
        /// The artwork as authored.
        case color
        /// The clear/glass variant, with the artwork's color dropped.
        case clear
        /// Every layer replaced by one tint, as the system does for a tinted home screen.
        case tinted(CGColor)
    }

    /// Which of the renderer's four draws to take.
    ///
    /// They differ in what is drawn around the artwork, not in the artwork itself.
    public enum Style: Hashable, Codable {
        /// The icon as the system draws it: chiclet, shadow and all.
        case standard
        /// No chiclet mask, so the artwork fills the canvas.
        case fullBleed(excludingChicletSpecularHighlights: Bool)
        /// The flattened form older shells expect.
        ///
        /// Nil takes the idiom the icon was finalized for.
        case legacy(idiom: RenditionKey.Idiom?, maskToIconShape: Bool)
        /// Artwork only, for a host drawing the glass chiclet itself.
        case systemGlass

        /// No chiclet mask, keeping the chiclet's specular highlights.
        public static var fullBleed: Style { .fullBleed(excludingChicletSpecularHighlights: false) }
    }

    /// Where the key light sits.
    ///
    /// The renderer keeps one light in three parameterizations and setting any of them moves the other two, so only one can be asked for.
    public enum Light: Hashable, Codable {
        /// Azimuth in radians.
        case angle(Double)
        /// Azimuth and elevation, both in radians.
        case spherical(azimuth: Double, elevation: Double)
        /// A direction vector, which the renderer normalizes.
        case cartesian(x: Double, y: Double, z: Double)
    }

    /// The outline the icon is cut to, in place of the platform's own rounded rect.
    ///
    /// A corner radius is a fraction of the chiclet's side, not points, and from 0.5 up it is a circle.
    public enum Shape: Hashable, Codable {
        /// A rounded rect, where nil takes the default corner radius.
        case roundedRect(cornerRadius: Double?)
        /// A stadium, which on a square canvas is a circle.
        case capsule
        /// A circle inscribed in the chiclet's frame.
        case circle
    }

    /// Which direction the icon is laid out for.
    ///
    /// Right-to-left mirrors the layers whose art is flippable.
    public enum LayoutDirection: Int, Hashable, Codable {
        // Zero is unspecified, which bakes as left-to-right
        case leftToRight = 1
        case rightToLeft = 2
    }

    /// Which revision of the glass look to draw.
    public enum DesignGeneration: Int, Hashable, Codable, CaseIterable, CustomStringConvertible {
        /// The louder launch material, with a stronger specular and an inner glow on the glyph.
        case generation26 = 1
        case generation27 = 2

        /// What the renderer draws when none is asked for.
        public static let latest = generation27

        public var description: String {
            switch self {
                case .generation26: return "Generation 26"
                case .generation27: return "Generation 27"
            }
        }
    }


    // MARK: -

    /// Everything about the render that isn't the artwork itself.
    ///
    /// The first group changes what gets baked, and the rest changes how a baked icon is drawn.
    /// A default `Options` renders exactly what the system does.
    public struct Options: Hashable, Codable {

        // Leaves out `mode`, whose tint is per render, and `locale`, which only means something to its own catalog
        private enum CodingKeys: String, CodingKey {
            case idiom, appearance, scale, layoutDirection, designGeneration, forcesClearBackground
            case usesLegacyInsetting, style, light, lightIntensity, canvasSize, allowsHDR
            case relativeIconInset, chicletDropShadow, shape, effectsAreEnabled
        }


        // MARK: -

        /// Which platform's icon shape and insets to use.
        ///
        /// Nil takes the idiom the stack itself was resolved for, so an iPhone icon isn't rendered with macOS geometry.
        public var idiom: RenditionKey.Idiom?
        /// How to light the glass.
        ///
        /// Nil takes the appearance the stack was authored for, which is what the system uses.
        public var appearance: LayeredIconAppearance?
        /// How the artwork's own colors are treated.
        public var mode: Mode = .color
        /// Multiplies the requested pixel size, the way a backing scale factor does:
        /// the image comes back `pixelSize * scale` on a side, drawn with the parameters for `pixelSize`.
        public var scale: Int
        /// Which direction the icon is laid out for, or nil for the system's.
        public var layoutDirection: LayoutDirection?
        /// Which localization's art the layers draw, falling back from region to language to the base art.
        ///
        /// Nil takes the process's preferred language.
        public var locale: Locale?
        /// The generation of the system's icon design to draw, or nil for the latest.
        public var designGeneration: DesignGeneration?
        /// Bakes the icon as though its background were transparent, whatever the artwork sets.
        ///
        /// Only the light appearance changes, since a dark icon renders the same either way.
        public var forcesClearBackground: Bool
        /// Whether the icon keeps the legacy insetting, which is also the current geometry:
        /// nil and true render the same, and false drops the inset so the chiclet fills the canvas.
        public var usesLegacyInsetting: Bool?

        /// Which of the renderer's draws to take.
        public var style: Style
        /// Where the key light sits, or nil for the system default.
        public var light: Light?
        /// How strongly the key light is cast, or nil for the system default.
        public var lightIntensity: Double?
        /// The canvas the icon is drawn into, which the image comes back at.
        ///
        /// Nil takes the size it was baked for.
        /// Setting it draws that bake at another size, so the shadow and blur stay the ones chosen for `pixelSize`.
        public var canvasSize: CGSize?
        /// Whether the icon may draw in HDR, or nil for whatever the display supports.
        public var allowsHDR: Bool?
        /// How far the chiclet sits in from the canvas edge, as a fraction of the canvas.
        ///
        /// Nil takes ``IconRenderer/defaultRelativeIconInset``.
        public var relativeIconInset: Double?
        /// Whether the chiclet casts a shadow, or nil for the system default.
        public var chicletDropShadow: Bool?
        /// The outline the icon is cut to, or nil for the platform's own rounded rect.
        public var shape: Shape?
        /// Whether the glass draws its specular, refraction and shadow, or the artwork is left flat.
        public var effectsAreEnabled: Bool

        public init(
            idiom: RenditionKey.Idiom? = nil,
            appearance: LayeredIconAppearance? = nil,
            mode: Mode = .color,
            scale: Int = 1,
            layoutDirection: LayoutDirection? = nil,
            locale: Locale? = nil,
            designGeneration: DesignGeneration? = nil,
            forcesClearBackground: Bool = false,
            usesLegacyInsetting: Bool? = nil,
            style: Style = .standard,
            light: Light? = nil,
            lightIntensity: Double? = nil,
            canvasSize: CGSize? = nil,
            allowsHDR: Bool? = nil,
            relativeIconInset: Double? = nil,
            chicletDropShadow: Bool? = nil,
            shape: Shape? = nil,
            effectsAreEnabled: Bool = true
        ) {
            self.idiom = idiom
            self.appearance = appearance
            self.mode = mode
            self.scale = scale
            self.layoutDirection = layoutDirection
            self.locale = locale
            self.designGeneration = designGeneration
            self.forcesClearBackground = forcesClearBackground
            self.usesLegacyInsetting = usesLegacyInsetting
            self.style = style
            self.light = light
            self.lightIntensity = lightIntensity
            self.canvasSize = canvasSize
            self.allowsHDR = allowsHDR
            self.relativeIconInset = relativeIconInset
            self.chicletDropShadow = chicletDropShadow
            self.shape = shape
            self.effectsAreEnabled = effectsAreEnabled
        }

        // The plain call only takes size, scale, device class, appearance and mode, so the rest needs a descriptor
        var needsFinalizationDescriptor: Bool {
            layoutDirection != nil
                || designGeneration != nil
                || forcesClearBackground
                || usesLegacyInsetting != nil
        }

        /// Converts the relative icon inset to pixels of a `pixelSize` render.
        ///
        /// - Returns: The inset in pixels, falling back to the default inset when none is set.
        public func iconInset(pixelSize: Int) -> Double {
            (relativeIconInset ?? IconRenderer.defaultRelativeIconInset) * Double(pixelSize)
        }
    }

    /// A layered icon read out of its catalog, ready to look up in CoreUI and draw.
    public struct PreparedIcon: @unchecked Sendable {
        let draw: () -> CGImage?

        /// Draws the icon, from any thread.
        ///
        /// - Returns: Nil wherever ``IconRenderer/image(for:in:pixelSize:options:)`` is.
        public func image() -> CGImage? { draw() }
    }


    // MARK: -

    /// The 1024 pixels layered icons are authored at.
    public static let defaultPixelSize = 1024

    private static let finalizationFeature = "Layered icon layout direction, design generation and insetting"
    private static let canvasFeature = "Layered icon canvas size and HDR options"
    private static let chicletFeature = "Layered icon inset, drop shadow and shape"
    private static let highlightsFeature = "Layered icon full-bleed specular highlights"

    /// Whether this machine has IconRendering.
    public static var isAvailable: Bool {
        guard #available(macOS 26.0, *) else { return false }
        return true
    }

    /// The color the system currently tints icons with.
    ///
    /// Nil when the user hasn't chosen tinted icons.
    public static var systemTintColor: CGColor? {
        let workspace = NSWorkspace.shared as NSObject
        guard workspace.responds(to: NSSelectorFromString("currentIconAppearanceConfiguration")),
              let configuration = workspace.value(forKey: "currentIconAppearanceConfiguration") as? NSObject,
              configuration.responds(to: NSSelectorFromString("resolvedIconTintColor"))
                else { return nil }

        return (configuration.value(forKey: "resolvedIconTintColor") as? NSColor)?.cgColor
    }


    // MARK: - Rendering

    /// Checks whether the stack under `stack` can be rendered:
    /// a layered icon or one of its groups that CoreUI finds, on a system with the framework.
    ///
    /// Checks without drawing, so it's much cheaper than calling ``image(for:in:pixelSize:options:)`` and testing for nil.
    public static func canRender(_ stack: RenditionKey, in catalog: Catalog) -> Bool {
        guard #available(macOS 26.0, *),
              let rendition = catalog.renditions[stack],
              let coreUI = catalog.coreUI?.catalog
                else { return false }

        return IconLookup(rendition, in: coreUI) != nil
    }

    /// Draws the layered icon under `stack`, or one of its groups cut from the chiclet.
    ///
    /// - Returns: Nil when the stack isn't a layered icon or group, before macOS 26,
    ///   for a group too small to isolate, when CoreUI doesn't find the icon for ``Options/locale``,
    ///   and when ``Options/style`` only draws the mode as a mask for the system to composite.
    public static func image(
        for stack: RenditionKey,
        in catalog: Catalog,
        pixelSize: Int = defaultPixelSize,
        options: Options = Options()
    ) -> CGImage? {
        preparedIcon(for: stack, in: catalog, pixelSize: pixelSize, options: options)?.image()
    }

    /// Reads the icon under `stack` from the catalog, leaving the draw for ``PreparedIcon/image()``, which can run on another thread.
    ///
    /// - Returns: Nil when the stack isn't a layered icon or group, and before macOS 26.
    public static func preparedIcon(
        for stack: RenditionKey,
        in catalog: Catalog,
        pixelSize: Int = defaultPixelSize,
        options: Options = Options()
    ) -> PreparedIcon? {
        guard #available(macOS 26.0, *),
              pixelSize > 0,
              let rendition = catalog.renditions[stack],
              [.iconLayerStack, .iconLayerGroup].contains(rendition.payloadInfo.layout),
              let coreUI = catalog.coreUI?.catalog
                else { return nil }

        return PreparedIcon {
            guard let icon = IconLookup(rendition, in: coreUI, locale: options.locale) else { return nil }

            var appearance = options.appearance ?? LayeredIconAppearance(coreUIAppearanceName: icon.stack.appearance)
            var mode = options.mode

            // A tinted icon's color is the user's pick, not the artwork's, so show it clear and lit
            if case .color = mode, appearance == .tinted {
                appearance = .light
                mode = .clear
            }

            guard drawsImage(options.style, mode: mode, appearance: appearance) else { return nil }

            func render(_ stack: CUINamedIconLayerStack) -> CGImage? {
                let size = CGSize(width: pixelSize, height: pixelSize)
                let finalized = finalizedIcon(
                    for: stack,
                    idiom: icon.idiom,
                    size: size,
                    appearance: appearance,
                    mode: mode,
                    options: options
                )

                return finalized.flatMap { draw($0, idiom: icon.idiom, options: options) }
            }

            return IconLookup.lock.withLock {
                guard let image = render(icon.stack) else { return nil }
                guard let background = icon.background else { return image }

                // IconRendering always paints a chiclet behind a group, so render it alone and keep the difference
                return render(background).flatMap(image.subtracting)
            }
        }
    }

    private static func drawsImage(_ style: Style, mode: Mode, appearance: LayeredIconAppearance) -> Bool {
        let isClear = if case .clear = mode { true } else { false }
        let isLightTinted = if case .tinted = mode { appearance != .dark } else { false }

        switch style {
            case .standard: return true
            case .legacy: return !isLightTinted
            case .fullBleed, .systemGlass: return !isClear && !isLightTinted
        }
    }

    // The descriptor call also fixes direction, insetting and background, so it's only used when asked
    @available(macOS 26.0, *)
    private static func finalizedIcon(
        for stack: CUINamedIconLayerStack,
        idiom: RenditionKey.Idiom?,
        size: CGSize,
        appearance: LayeredIconAppearance,
        mode: Mode,
        options: Options
    ) -> ICRFinalizedIcon? {
        let device = deviceClass(for: options.idiom ?? idiom)
        let lighting = icrAppearance(for: appearance)
        let render = renderingMode(for: mode)
        let scale = Int64(max(1, options.scale))

        guard options.needsFinalizationDescriptor, #available(macOS 27.0, *) else {
            if options.needsFinalizationDescriptor {
                CoreUICompatibility.shared.reportMissing(finalizationFeature)
            }

            return stack.finalizedIcon(
                with: size,
                scale: scale,
                deviceClass: device.rawValue,
                appearance: lighting.rawValue,
                renderingMode: render
            )
        }

        let descriptor = ICRFinalizationDescriptor(
            size: size,
            scale: scale,
            deviceClass: device,
            appearance: lighting,
            renderingMode: render
        )
        if let layoutDirection = options.layoutDirection {
            descriptor.layoutDirection = UInt64(layoutDirection.rawValue)
        }
        if let designGeneration = options.designGeneration {
            descriptor.designGeneration = icrDesignGeneration(for: designGeneration)
        }
        descriptor.forceClearBackground = options.forcesClearBackground

        // 27.0 betas 1 to 4 pass #available but have no insetting on the descriptor
        if descriptor.responds(to: #selector(setter: ICRFinalizationDescriptor.useLegacyInsetting)) {
            descriptor.useLegacyInsetting = options.usesLegacyInsetting.map(NSNumber.init(value:))
        }
        else if options.usesLegacyInsetting != nil {
            CoreUICompatibility.shared.reportMissing(finalizationFeature)
        }

        return try? stack.finalizedIcon(with: descriptor)
    }

    @available(macOS 26.0, *)
    private static func draw(
        _ finalized: ICRFinalizedIcon,
        idiom: RenditionKey.Idiom?,
        options: Options
    ) -> CGImage? {
        let configuration = ICRGlobalConfiguration()
        configuration.effectsAreEnabled = options.effectsAreEnabled

        // Early 26.0 betas pass #available but have no inset, drop shadow or shape on the configuration
        if configuration.responds(to: #selector(setter: ICRGlobalConfiguration.relativeIconInset)) {
            configuration.relativeIconInset = options.relativeIconInset.map(NSNumber.init(value:))
            configuration.chicletDropShadow = options.chicletDropShadow.map(NSNumber.init(value:))
            if let shape = options.shape {
                configuration.encapsulationShape = encapsulationShape(for: shape)
            }
        }
        else if options.relativeIconInset != nil || options.chicletDropShadow != nil || options.shape != nil {
            CoreUICompatibility.shared.reportMissing(chicletFeature)
        }

        if #available(macOS 27.0, *) {
            configuration.allowHDR = options.allowsHDR.map(NSNumber.init(value:))

            // 27.0 betas 1 to 4 pass #available but have no canvas size
            if configuration.responds(to: #selector(setter: ICRGlobalConfiguration.canvasSize)) {
                if let canvasSize = options.canvasSize {
                    configuration.canvasSize = canvasSize
                }
            }
            else if options.canvasSize != nil {
                CoreUICompatibility.shared.reportMissing(canvasFeature)
            }
        }
        else if options.allowsHDR != nil || options.canvasSize != nil {
            CoreUICompatibility.shared.reportMissing(canvasFeature)
        }
        if let lightIntensity = options.lightIntensity {
            configuration.lightIntensity = lightIntensity
        }
        switch options.light {
            case .angle(let radians): configuration.lightAngle = radians
            case .spherical(let azimuth, let elevation):
                configuration.lightAngles = ICRUnitSphericalCoordinates(
                    azimuth: azimuth,
                    elevation: elevation
                )
            case .cartesian(let x, let y, let z):
                configuration.lightDirection = ICRUnitCartesianCoordinates(x: x, y: y, z: z)
            case nil: break
        }

        let drawn: Unmanaged<CGImage>?
        switch options.style {
            case .standard:
                drawn = finalized.renderedIcon(with: configuration)
            case .fullBleed(let excludingHighlights):
                let selector = #selector(ICRFinalizedIcon.renderedFullBleedIcon(with:excludeChicletSpecularHighlights:))
                if finalized.responds(to: selector) {
                    drawn = finalized.renderedFullBleedIcon(
                        with: configuration,
                        excludeChicletSpecularHighlights: excludingHighlights
                    )
                }
                else {
                    CoreUICompatibility.shared.reportMissing(highlightsFeature)
                    drawn = finalized.renderedFullBleedIcon(with: configuration)
                }
            case .legacy(let legacyIdiom, let maskToIconShape):
                drawn = finalized.renderedLegacyCompatibleIcon(
                    with: configuration,
                    for: deviceClass(for: legacyIdiom ?? options.idiom ?? idiom),
                    maskToIconShape: maskToIconShape
                )
            case .systemGlass:
                drawn = finalized.renderedSystemGlassCompatibleIcon(with: configuration)
        }
        return drawn?.takeUnretainedValue()
    }


    // MARK: - Support

    private static func deviceClass(for idiom: RenditionKey.Idiom?) -> ICRIconDeviceClass {
        switch idiom {
            case .iphone: return .phone
            case .ipad, .macCatalyst: return .pad
            case .tv: return .TV
            case .carPlay: return .car
            case .watch: return .watch
            case .marketing: return .marketing
            case .mac, .universal, .home, nil: return .mac
            case .vision: return .vision
        }
    }

    private static func icrAppearance(for appearance: LayeredIconAppearance) -> ICRAppearance {
        switch appearance {
            case .light: return .light
            case .dark: return .dark
            case .tinted: return .tinted
        }
    }

    @available(macOS 26.0, *)
    private static func renderingMode(for mode: Mode) -> ICRRenderingMode {
        switch mode {
            case .color: return .color
            case .clear: return .clear
            case .tinted(let color):
                let tint = color.sRGBComponents ?? (red: 0, green: 0, blue: 0, alpha: 1)
                return ICRRenderingMode.tint(
                    withRed: tint.red,
                    green: tint.green,
                    blue: tint.blue,
                    alpha: tint.alpha
                )
        }
    }

    private static func icrDesignGeneration(for generation: DesignGeneration) -> ICRDesignGeneration {
        switch generation {
            case .generation26: return .generation26
            case .generation27: return .generation27
        }
    }

    @available(macOS 26.0, *)
    private static func encapsulationShape(for shape: Shape) -> CUIEncapsulationShape {
        switch shape {
            case .roundedRect(let cornerRadius):
                guard let cornerRadius else { return CUIEncapsulationShape.newRoundedRect() }
                return CUIEncapsulationShape.newRoundedRect(withCornerRadius: cornerRadius)
            case .capsule: return CUIEncapsulationShape.newCapsule()
            case .circle: return CUIEncapsulationShape.newCircle()
        }
    }

}


// MARK: - Geometry

extension IconRenderer {

    /// How far in from the canvas edge the chiclet sits by default,
    /// as a fraction of the canvas: 100 of 1024, on every platform.
    public static let defaultRelativeIconInset = 100.0 / 1024

    /// Finds where the chiclet lands in a render of the stack under `stack`.
    ///
    /// A full-bleed render gives the whole canvas with square corners,
    /// and without legacy insetting the chiclet fills the canvas whatever ``Options/relativeIconInset`` is.
    ///
    /// - Returns: The chiclet's frame and corner radius as fractions of the canvas side, for corners `CALayerCornerCurve.continuous` draws.
    public static func chicletOutline(
        for stack: RenditionKey,
        options: Options = Options()
    ) -> (frame: CGRect, cornerRadius: CGFloat) {
        if case .fullBleed = options.style {
            return (CGRect(x: 0, y: 0, width: 1, height: 1), 0)
        }

        let inset = options.usesLegacyInsetting == false
            ? 0
            : options.relativeIconInset ?? defaultRelativeIconInset
        let frame = CGRect(x: 0, y: 0, width: 1, height: 1).insetBy(dx: inset, dy: inset)

        // A watch icon is a circle unless told otherwise. Every other platform's is a rounded rect.
        let idiom = options.idiom ?? stack.idiom
        let shape = options.shape ?? (idiom == .watch ? .circle : .roundedRect(cornerRadius: nil))

        switch shape {
            case .roundedRect(let cornerRadius):
                return (frame, min(cornerRadius ?? defaultCornerRadius, 0.5) * frame.width)
            case .capsule, .circle:
                return (frame, min(frame.width, frame.height) / 2)
        }
    }

}


// MARK: - Environment

extension IconRenderer {

    /// CoreUI's default chiclet corner radius, as a fraction of the chiclet's side: 0.26, or 214.24 of the 824 a 1024 icon's chiclet spans.
    public static var defaultCornerRadius: Double {
        guard #available(macOS 26.0, *) else { return 0 }

        return CUIEncapsulationShape.defaultRoundedRectCornerRadius
    }

    /// Whether the renderer fell back to software, which draws the same pixels more slowly.
    ///
    /// Always false before macOS 26.1.
    public static var isUsingSoftwareRenderer: Bool {
        guard #available(macOS 26.1, *), hasEnvironment else { return false }
        return ICREnvironment.current.isUsingSoftwareRenderer
    }

    /// The renderer's build and device, as it reports them itself.
    ///
    /// Nil before macOS 26.1.
    public static var environmentDescription: String? {
        guard #available(macOS 26.1, *), hasEnvironment else { return nil }
        return ICREnvironment.current.infoString
    }

    // 26.1 beta 1 passes #available but doesn't have the class
    private static var hasEnvironment: Bool { NSClassFromString("ICREnvironment") != nil }

    // Early 26.0 betas pass #available but don't have the class
    private static var hasTexturePool: Bool { NSClassFromString("ICRTexturePool") != nil }

    /// Drops everything in the renderer's shared Metal texture cache, for a host that wants the memory back.
    public static func clearTextureCache() {
        guard #available(macOS 26.0, *), hasTexturePool else { return }
        ICRTexturePool.clear()
    }

    /// Bounds the renderer's shared Metal texture cache.
    public static func setTextureCacheCapacity(bytes: Int) {
        guard #available(macOS 26.0, *), hasTexturePool else { return }
        ICRTexturePool.setCapacityBytes(Int64(bytes))
    }

}
