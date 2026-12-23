import CoreGraphics
import Foundation

/// Rebuilds an Icon Composer `.icon` bundle from a layered icon compiled into a catalog.
///
/// What `actool` drops can't come back: hidden layers, a group's own position (folded into its layers' frames), and parentheses in group names.
/// A translation can come back a point off.
public enum ComposedIconExporter {

    /// Writes the layered icon `name` in `catalog` to `url` as a `.icon` bundle, replacing whatever is there.
    ///
    /// - Throws: ``AuthoringError/composedIconNotFound(_:)`` when the catalog has no layered icon by that name,
    ///   and ``AuthoringError/failedToWriteFile(_:)`` when the bundle can't be written.
    public static func export(named name: String, from catalog: Catalog, to url: URL) throws(AuthoringError) {
        guard let reader = Reader(name: name, catalog: catalog) else { throw .composedIconNotFound(name) }
        let composition = reader.composition()

        do {
            let fileManager = FileManager.default
            if fileManager.fileExists(atPath: url.path) {
                try fileManager.removeItem(at: url)
            }

            let assetsURL = url.appendingPathComponent("Assets")
            try fileManager.createDirectory(at: assetsURL, withIntermediateDirectories: true)
            try composition.jsonData().write(to: url.appendingPathComponent("icon.json"))

            for (path, asset) in reader.assets {
                let file = assetsURL.appendingPathComponent(path)
                try fileManager.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
                try catalog.export(asset.key, to: file)
            }
        }
        catch {
            throw .failedToWriteFile(url)
        }
    }

}


private typealias Peers<Value> = [(appearance: LayeredIconAppearance, value: Value)]


// MARK: - Reader

extension ComposedIconExporter {

    fileprivate final class Reader {

        struct Snapshot {
            let appearance: LayeredIconAppearance
            let stack: RenditionLayerStack
            let background: Rendition?
            let groups: [Group]
        }

        struct Group {
            let key: RenditionKey
            let name: String
            let stack: RenditionLayerStack
            let reference: RenditionLayerReference
        }

        struct Asset {
            let language: String?
            let key: RenditionKey
        }


        // MARK: -

        let snapshots: [Snapshot]

        private(set) var assets: [String: Asset] = [:]

        private let catalog: Catalog

        private var base: Snapshot { snapshots[0] }
        private var canvas: CGSize { base.stack.size }


        // MARK: - Lifecycle

        init?(name: String, catalog: Catalog) {
            let snapshots = Self.snapshots(of: name, in: catalog)
            guard !snapshots.isEmpty else { return nil }

            self.snapshots = snapshots
            self.catalog = catalog
        }

        private static func snapshots(of name: String, in catalog: Catalog) -> [Snapshot] {
            var stacks: [(key: RenditionKey, stack: RenditionLayerStack)] = []
            for rendition in catalog.renditions(named: name) where rendition.kind == .layerStack {
                guard let stack = catalog.layerStack(at: rendition.key)?.content, stack.kind == .iconStack else { continue }

                stacks.append((rendition.key, stack))
            }
            guard let idiom = stacks.first?.key[.idiom] else { return [] }

            var byAppearance: [LayeredIconAppearance: Snapshot] = [:]
            for (key, stack) in stacks where key[.idiom] == idiom {
                guard let appearance = catalog.iconAppearance(of: key), byAppearance[appearance] == nil else { continue }

                var groups: [Group] = []
                var background: Rendition?
                for (index, reference) in stack.layers.enumerated() {
                    guard let target = catalog.targets(of: reference, in: key).content,
                          let rendition = catalog.renditions[target]
                            else { continue }

                    if let group = catalog.layerStack(at: target)?.content {
                        guard group.kind == .iconGroup else { continue }

                        groups.append(Group(key: target, name: rendition.name, stack: group, reference: reference))
                    }
                    else if index == 0 {
                        background = rendition
                    }
                }

                byAppearance[appearance] = Snapshot(appearance: appearance, stack: stack, background: background, groups: groups)
            }

            return [LayeredIconAppearance.light, .dark, .tinted].compactMap { byAppearance[$0] }
        }


        // MARK: - Composition

        func composition() -> IconComposition {
            // Back to front in the stack, front to back in the file
            let groups = base.groups.reversed().map { group(peers(of: $0)) }

            var composition = IconComposition(groups: groups)
            composition.fill = backgroundFill()
            composition.supportedPlatforms = .init(circles: ["watchOS"], squares: .shared)
            composition.languages = Set(assets.values.compactMap(\.language)).sorted().nilIfEmpty
            composition.features = Self.features(of: groups).nilIfEmpty

            return composition
        }

        private func backgroundFill() -> IconComposition.Specialized<IconComposition.Fill>? {
            let fills: Peers<IconComposition.Fill> = snapshots.compactMap { snapshot in
                snapshot.background.flatMap { IconComposition.Fill($0, in: catalog) }.map { (snapshot.appearance, $0) }
            }
            guard let light = fills.first?.value else { return nil }

            let overrides = fills.dropFirst().filter { $0.value != ($0.appearance == .dark ? .systemDark : light) }
            return IconComposition.Specialized(light, overriding: Array(overrides))
        }

        private static func features(of groups: [IconComposition.Group]) -> [IconComposition.Feature] {
            let placements = Set(groups.flatMap { $0.specular?.values ?? [] })
            var features: [IconComposition.Feature] = []

            if groups.contains(where: { $0.refractivity != nil }) {
                features.append(.refractivity)
            }
            if !placements.isDisjoint(with: [.inside, .outside]) {
                features.append(.specularLocation)
            }

            return features
        }


        // MARK: - Groups

        private func peers(of group: Group) -> Peers<Group> {
            snapshots.compactMap { snapshot in
                snapshot.groups.first { $0.name == group.name }.map { (snapshot.appearance, $0) }
            }
        }

        private func group(_ peers: Peers<Group>) -> IconComposition.Group {
            let references = peers.map { ($0.appearance, $0.value.reference) }

            // Layers line up across appearances by position
            let layers = peers[0].value.stack.layers.indices.reversed().compactMap { index in
                let references: Peers<RenditionLayerReference> = peers.compactMap { appearance, group in
                    group.stack.layers.indices.contains(index) ? (appearance, group.stack.layers[index]) : nil
                }

                return layer(references, in: peers[0].value.key)
            }

            var group = IconComposition.Group(name: Self.authoredName(of: peers[0].value.name), layers: layers)
            group.opacity = specialized(references) { $0.opacity.tidied }.unlessAll(1)
            group.blendMode = specialized(references) { IconComposition.BlendMode($0.blendMode) }.unlessAll(.normal)
            group.blurMaterial = specialized(references) { $0.blurStrength == 0 ? .none : .strength($0.blurStrength.tidied) }
                .unlessAll(.none)
            group.lighting = specialized(references) { IconComposition.Lighting($0.specularMode) }
            group.shadow = specialized(references) { reference in
                IconComposition.Shadow(kind: .init(reference.shadowStyle), opacity: reference.shadowOpacity.tidied)
            }
            group.specular = specialized(references) { IconComposition.Specular($0) }
            group.translucency = specialized(references) { IconComposition.Translucency(enabled: true, value: $0.translucency.tidied) }
            group.refractivity = specialized(references) { reference in
                IconComposition.Refractivity(
                    enabled: reference.refractionStrength != 0 || reference.refractionHeight != 0,
                    strength: reference.refractionStrength.tidied,
                    depth: reference.refractionHeight.tidied
                )
            }
            .unlessAll(IconComposition.Refractivity(enabled: false, strength: 0, depth: 0))

            return group
        }

        private static func authoredName(of groupName: String) -> String? {
            let name = groupName.split(separator: "/").last.map(String.init) ?? groupName
            let isNumbered = name.hasPrefix("Group ") && Int(name.dropFirst("Group ".count)) != nil

            return name == "Group" || isNumbered ? nil : name
        }


        // MARK: - Layers

        private func layer(_ peers: Peers<RenditionLayerReference>, in group: RenditionKey) -> IconComposition.Layer? {
            guard let reference = peers.first?.value,
                  let key = catalog.targets(of: reference, in: group).content,
                  let art = catalog.renditions[key]
                    else { return nil }

            let name = art.name.components(separatedBy: "_Assets/").last ?? art.name
            let fileName = "\(name).\(catalog.exportFileExtension(of: key) ?? "png")"
            collectAssets(for: art, as: fileName)

            let artSize = catalog.naturalSize(of: key)
            var layer = IconComposition.Layer(name: name, imageName: fileName)
            layer.opacity = specialized(peers) { $0.opacity.tidied }.unlessAll(1)
            layer.blendMode = specialized(peers) { IconComposition.BlendMode($0.blendMode) }.unlessAll(.normal)
            layer.glass = specialized(peers) { $0.hasLightingEffects }
            layer.position = specialized(peers) { IconComposition.Position(frame: $0.frame, artSize: artSize, canvas: canvas) }
            layer.fill = fill(of: peers)

            if art.attributes.isFlippable {
                layer.assetMirroring = .init(IconComposition.AssetMirroring(mirrorable: true))
            }

            return layer
        }

        private func collectAssets(for art: Rendition, as fileName: String) {
            var best: [UInt16: RenditionKey] = [:]
            for variant in catalog.renditions(named: art.name) {
                let key = variant.key
                guard key[.identifier] == art.key[.identifier], catalog.exportFileExtension(of: key) != nil else { continue }

                if let current = best[key[.localization]], current[.displayGamut] >= key[.displayGamut] { continue }
                best[key[.localization]] = key
            }

            for (localization, key) in best {
                if localization == 0 {
                    assets[fileName] = Asset(language: nil, key: key)
                }
                else if let language = catalog.localizations.first(where: { $0.identifier == localization })?.name {
                    assets["\(language).lproj/\(fileName)"] = Asset(language: language, key: key)
                }
            }
        }

        private func fill(of peers: Peers<RenditionLayerReference>) -> IconComposition.Specialized<IconComposition.Fill> {
            let names: Peers<String?> = peers.map { ($0.appearance, $0.value.fillName) }

            // Spelled out, since `actool` can give a layer with no fill key the automatic one
            guard names.contains(where: { $0.value != nil }) else { return IconComposition.Specialized(.none) }

            if let background = base.background,
               names.allSatisfy({ $0.value == nil || $0.value == background.name })
            {
                return IconComposition.Specialized(.automatic)
            }

            return specialized(names) { name in
                guard let name, let fill = catalog.renditions(named: name).first else { return IconComposition.Fill.none }

                return IconComposition.Fill(fill, in: catalog) ?? .none
            }
        }

    }

}


// MARK: - Specializing

private func specialized<Source, Value>(
    _ peers: Peers<Source>,
    _ value: (Source) -> Value
) -> IconComposition.Specialized<Value> {
    let base = value(peers[0].value)
    let overrides = peers.dropFirst().map { ($0.appearance, value($0.value)) }.filter { $0.1 != base }

    return IconComposition.Specialized(base, overriding: overrides)
}


private extension IconComposition.Specialized {

    var values: [Value] {
        (value.map { [$0] } ?? []) + specializations.map(\.value)
    }

    init(_ base: Value, overriding overrides: Peers<Value>) {
        if overrides.isEmpty {
            self.init(base)
        }
        else {
            self.init(specializations: [IconComposition.Specialization(value: base)] + overrides.map {
                IconComposition.Specialization(appearance: IconComposition.Appearance($0.appearance), value: $0.value)
            })
        }
    }

    func unlessAll(_ value: Value) -> Self? {
        self.value == value && specializations.isEmpty ? nil : self
    }

}


// MARK: - Values

private extension IconComposition.Appearance {

    init(_ appearance: LayeredIconAppearance) {
        switch appearance {
            case .light: self = .light
            case .dark: self = .dark
            case .tinted: self = .tinted
        }
    }

}


private extension IconComposition.BlendMode {

    init(_ blendMode: Rendition.Attributes.BlendMode) {
        switch CGBlendMode(rawValue: blendMode.rawValue) {
            case .multiply: self = .multiply
            case .screen: self = .screen
            case .overlay: self = .overlay
            case .darken: self = .darken
            case .lighten: self = .lighten
            case .softLight: self = .softLight
            case .hardLight: self = .hardLight
            case .plusDarker: self = .plusDarker
            case .plusLighter: self = .plusLighter
            default: self = .normal
        }
    }

}


private extension IconComposition.Lighting {

    init(_ mode: RenditionLayerReference.SpecularMode) {
        switch mode {
            case .individual: self = .individual
            case .combined: self = .combined
        }
    }

}


private extension IconComposition.Shadow.Kind {

    init(_ style: RenditionLayerReference.ShadowStyle?) {
        switch style {
            case .none?: self = .none
            case .automatic?: self = .automatic
            case .vibrant?: self = .layerColor
            case .neutral?, nil: self = .neutral
        }
    }

}


private extension IconComposition.Specular {

    init(_ reference: RenditionLayerReference) {
        guard reference.hasSpecular else {
            self = .off
            return
        }

        switch reference.specularPlacement {
            case .inside?: self = .inside
            case .outside?: self = .outside
            case .automatic?, nil: self = .automatic
        }
    }

}


private extension IconComposition.Position {

    init(frame: CGRect, artSize: CGSize?, canvas: CGSize) {
        let size = artSize ?? frame.size
        let scale = size.width > 0 ? frame.width / size.width : 1

        self.init(
            scale: (scale * 100).rounded() / 100,
            translation: IconComposition.Point(x: (frame.midX - canvas.width / 2).rounded(), y: (frame.midY - canvas.height / 2).rounded())
        )
    }

}


private extension IconComposition.Fill {

    init?(_ rendition: Rendition, in catalog: Catalog) {
        if rendition.name.hasSuffix("_Assets/system-light") {
            self = .systemLight
            return
        }
        if rendition.name.hasSuffix("_Assets/system-dark") {
            self = .systemDark
            return
        }

        switch try? catalog.content(of: rendition.key) {
            case .color(let color):
                guard let color = IconComposition.Color(color.cgColor) else { return nil }
                self = .solid(color)

            case .namedColorGradient(let gradient):
                var colors: [IconComposition.Color] = []
                for stop in gradient.colorStops {
                    guard let name = stop.name,
                          let color = catalog.color(named: name, appearance: rendition.key[.appearance]),
                          let converted = IconComposition.Color(color)
                            else { continue }

                    colors.append(converted)
                }
                let orientation = IconComposition.Orientation(gradient)

                // A one-stop gradient is the base color Icon Composer spreads into a ramp itself
                switch colors.count {
                    case 0: return nil
                    case 1: self = .automaticGradient(colors[0], orientation: orientation)
                    default: self = .linearGradient(colors, orientation: orientation)
                }

            default:
                return nil
        }
    }

}


private extension IconComposition.Orientation {

    init?(_ gradient: RenditionNamedGradient) {
        guard let start = gradient.startPoint,
              let end = gradient.endPoint,
              start != CGPoint(x: 0.5, y: 0) || end != CGPoint(x: 0.5, y: 1)
                else { return nil }

        self.init(
            start: IconComposition.Point(x: start.x.tidied, y: start.y.tidied),
            stop: IconComposition.Point(x: end.x.tidied, y: end.y.tidied)
        )
    }

}


private extension IconComposition.Color {

    static let spaces: [String: Space] = [
        CGColorSpace.displayP3 as String: .displayP3,
        CGColorSpace.sRGB as String: .sRGB,
        CGColorSpace.extendedSRGB as String: .extendedSRGB,
        CGColorSpace.extendedGray as String: .extendedGray,
        CGColorSpace.genericGrayGamma2_2 as String: .gray,
        CGColorSpace.linearGray as String: .gray,
    ]

    init?(_ color: CGColor) {
        if let space = color.colorSpace?.name.flatMap({ Self.spaces[$0 as String] }),
           let components = color.components
        {
            self.init(space: space, components: components.map(\.tidied))
        }
        else if let extended = CGColorSpace(name: CGColorSpace.extendedSRGB),
                let components = color.converted(to: extended, intent: .defaultIntent, options: nil)?.components
        {
            self.init(space: .extendedSRGB, components: components.map(\.tidied))
        }
        else {
            return nil
        }
    }

}


// MARK: - Support

private extension BinaryFloatingPoint {

    var tidied: Double { Double(Float(self).description) ?? Double(self) }

}
