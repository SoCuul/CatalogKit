import CCoreUI
import Foundation

@available(macOS 26.0, *)
struct IconLookup {

    // CoreUI can't resolve or draw two icons at once: lookups assert and draws over-release
    static let lock = NSLock()

    let stack: CUINamedIconLayerStack

    let background: CUINamedIconLayerStack?

    let idiom: RenditionKey.Idiom?


    // MARK: - Lifecycle

    init?(_ rendition: Rendition, in coreUI: CUICatalog, locale: Locale? = nil) {
        Self.lock.lock()
        defer { Self.lock.unlock() }

        let (name, key) = (rendition.name, rendition.key)
        switch rendition.payloadInfo.layout {
            case .iconLayerStack:
                guard let stack = Self.icon(named: name, key: key, in: coreUI, locale: locale) else { return nil }

                self.stack = stack
                self.background = nil

            case .iconLayerGroup:
                guard let stack = Self.group(named: name, key: key, in: coreUI, locale: locale) else { return nil }

                self.stack = stack
                self.background = Self.group(named: name, key: key, in: coreUI, chicletOnly: true, locale: locale)

            default:
                return nil
        }

        self.idiom = key.idiom
    }


    // MARK: - Lookups

    // By name and appearance, as the system asks, enumerating resolves layers with no variant context
    private static func icon(
        named name: String,
        key: RenditionKey,
        in catalog: CUICatalog,
        locale: Locale?
    ) -> CUINamedIconLayerStack? {
        let appearance = Int64(key[.appearance])

        return catalog.iconLayerStack(
            withName: name,
            scaleFactor: 1,
            deviceIdiom: Int64(key[.idiom]),
            deviceSubtype: 0,
            displayGamut: UInt64(key[.displayGamut]),
            appearanceName: appearance == 0 ? nil : catalog._name(forAppearanceIdentifier: appearance),
            locale: locale
        )
    }

    private static func group(
        named name: String,
        key: RenditionKey,
        in catalog: CUICatalog,
        chicletOnly: Bool = false,
        locale: Locale?
    ) -> CUINamedIconLayerStack? {
        guard let iconName = name.split(separator: "/").first.map(String.init),
              iconName != name,
              let icon = icon(named: iconName, key: key, in: catalog, locale: locale),
              let layers = icon.layers as? [CUINamedLookup],
              let index = layers.firstIndex(where: { $0.name == name })
                else { return nil }

        // Nothing to take back out where the group is itself the layer the chiclet is read from
        guard !chicletOnly else {
            guard index != 0 else { return nil }

            icon.layers = [layers[0]]
            return icon
        }

        icon.layers = index == 0 ? [layers[0]] : [layers[0], layers[index]]
        reveal(layers[index])
        return icon
    }

    // A group zeroed out for this appearance would preview as an empty chiclet.
    // One with only some layers hidden is deliberate, so it's left alone.
    private static func reveal(_ group: CUINamedLookup) {
        guard let group = group as? CUINamedIconLayerGroup else { return }

        if group.opacity == 0 { group.opacity = 1 }

        // Raster and SVG layers share no class that has an opacity
        let images = group.layers?.compactMap { $0 as? CUINamedLayerImage } ?? []
        let vectors = group.layers?.compactMap { $0 as? CUINamedLayerVectorSVGImage } ?? []
        guard !images.isEmpty || !vectors.isEmpty,
              images.allSatisfy({ $0.opacity == 0 }),
              vectors.allSatisfy({ $0.opacity == 0 })
                else { return }

        images.forEach { $0.opacity = 1 }
        vectors.forEach { $0.opacity = 1 }
    }

}
