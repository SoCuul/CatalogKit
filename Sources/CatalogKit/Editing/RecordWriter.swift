import CoreGraphics
import Foundation

struct RecordWriter {

    struct Step {
        var write: StoreWrite

        var inverse: StoreWrite?
    }

    struct Plan {
        var steps: [Step] = []

        var invalidates: [RenditionKey] = []

        mutating func add(_ write: StoreWrite, undoneBy inverse: StoreWrite? = nil) {
            steps.append(Step(write: write, inverse: inverse))
        }
    }


    // MARK: -

    let catalog: Catalog
    let store: RecordStore

    private var format: RenditionKey.Format { catalog.keyFormat }

    func plan(for operation: Transaction.Operation) throws(EditError) -> Plan {
        switch operation {
            case .setContent(let content, let key): return try setContent(content, of: key)
            case .setAttributes(let attributes, let key): return try setAttributes(attributes, of: key)
            case .remove(let key): return try remove(key)
            case .insert(let insertion): return try insert(insertion)
            case .renameAsset(let name, let newName): return try renameAsset(name, to: newName)

            case .setThemeColor(let color): return try setThemeColor(color, as: color.id)
            case .setThemeFont(let font): return try setThemeFont(font, as: font.selector)
            case .setThemeFontSize(let size): return try setThemeFontSize(size, as: size.selector)
            case .removeThemeColor(let id): return try setThemeColor(nil, as: id)
            case .removeThemeFont(let selector): return try setThemeFont(nil, as: selector)
            case .removeThemeFontSize(let selector): return try setThemeFontSize(nil, as: selector)

            case .setGlobals(let globals):
                return Plan(steps: [Step(write: .globals(globals), inverse: .globals(catalog.globals))])
        }
    }


    // MARK: - Theme tables

    private func setThemeColor(_ color: ThemeColor?, as id: ThemeColor.ID) throws(EditError) -> Plan {
        let current = catalog.themeColors[id]
        guard color != nil || current != nil else { throw EditError(.nameNotFound) }

        return Plan(steps: [Step(write: .themeColor(id, color), inverse: .themeColor(id, current))])
    }

    private func setThemeFont(_ font: ThemeFont?, as selector: String) throws(EditError) -> Plan {
        let current = catalog.themeFonts[selector]
        guard font != nil || current != nil else { throw EditError(.nameNotFound) }

        return Plan(steps: [Step(write: .themeFont(selector, font), inverse: .themeFont(selector, current))])
    }

    private func setThemeFontSize(_ size: ThemeFontSize?, as selector: String) throws(EditError) -> Plan {
        let current = catalog.themeFontSizes[selector]
        guard size != nil || current != nil else { throw EditError(.nameNotFound) }

        return Plan(steps: [Step(write: .themeFontSize(selector, size), inverse: .themeFontSize(selector, current))])
    }


    // MARK: - Records

    private func setAttributes(_ attributes: Rendition.Attributes, of key: RenditionKey) throws(EditError) -> Plan {
        let (rendition, stored) = try storedRecord(of: key)

        var patched = stored
        patched.attributes = attributes
        guard patched.bytes() != stored.bytes() else { return Plan() }

        let verifier = Verifier(catalog: catalog)
        try verifier.check(patched, stores: attributes, at: key)
        try verifier.check(patched, keepsContentOf: stored, for: rendition)

        return Plan(steps: [Step(write: .record(format.stored(key), patched.bytes()))])
    }

    private func setContent(_ content: RenditionContent, of key: RenditionKey) throws(EditError) -> Plan {
        let (rendition, stored) = try storedRecord(of: key)

        guard let codec = RenditionCodecRegistry.codec(for: rendition.kind), codec.supportsEncoding else {
            throw EditError(key, .unsupportedContent)
        }

        let raw = codec.requiresThemeStore
            ? catalog.coreUIRendition(of: key)
            : catalog.coreUIRendition(reading: stored.bytes(), key: key)
        guard let raw, let original = try? catalog.content(of: key) else {
            throw EditError(key, .unsupportedContent)
        }

        let result = try codec.encode(EncodeContext(
            rendition: rendition,
            content: content,
            original: original,
            raw: raw,
            record: stored,
            format: format,
            catalog: catalog
        ))

        var plan = Plan(invalidates: result.invalidates)
        for write in result.writes {
            let bytes = write.record.bytes()
            guard bytes != catalog.storedRecord(of: write.key) else { continue }

            if write.key == key {
                // The geometry is the codec's to set: artwork of another size rescales it
                var attributes = rendition.attributes
                attributes.geometry = write.record.attributes.geometry

                try Verifier(catalog: catalog).check(write.record, stores: attributes, at: key)
            }

            plan.add(.record(format.stored(write.key), bytes))
        }

        return plan
    }

    private func remove(_ key: RenditionKey) throws(EditError) -> Plan {
        guard let rendition = catalog.renditions[key] else { throw EditError(key, .renditionNotFound) }

        var plan = Plan()

        // Refiled as is, so undo restores a name a save dropped with the asset's last rendition
        if let name = rendition.assetName, let entry = store.facet(named: name) {
            plan.add(.facet(name, entry))
        }

        plan.add(.record(format.stored(key), nil))
        addRenditionCount(catalog.header.renditionCount &- 1, to: &plan)
        return plan
    }

    private func storedRecord(of key: RenditionKey) throws(EditError) -> (Rendition, CSIRecord) {
        guard let rendition = catalog.renditions[key], let record = catalog.record(of: key) else {
            throw EditError(key, .renditionNotFound)
        }

        return (rendition, record)
    }

    private func addRenditionCount(_ count: UInt32, to plan: inout Plan) {
        plan.add(.renditionCount(count), undoneBy: .renditionCount(catalog.header.renditionCount))
    }


    // MARK: - Insertion

    private func insert(_ insertion: Transaction.Insertion) throws(EditError) -> Plan {
        let key = insertion.key
        guard let record = insertion.record else { throw EditError(key, .renditionNotFound) }
        guard !insertion.isFromProKit else { throw EditError(key, .unsupportedContent) }
        guard format.key(format.stored(key)) == key else { throw EditError(key, .keyNotStorable) }

        // What CoreUI reads through its theme store points at other records by key
        let pointsAtRecords = RenditionCodecRegistry.codec(for: insertion.kind)?.requiresThemeStore ?? false
        guard !insertion.isRekeyed || !pointsAtRecords else { throw EditError(key, .unsupportedContent) }

        var plan = Plan()
        if let appearance = insertion.appearance {
            guard let isFiled = Self.files(appearance, among: catalog.appearances) else {
                throw EditError(key, .appearanceConflict)
            }

            if !isFiled {
                plan.add(.appearance(appearance.name, appearance), undoneBy: .appearance(appearance.name, nil))
            }
        }
        if let localization = insertion.localization {
            guard let isFiled = Self.files(localization, among: catalog.localizations) else {
                throw EditError(key, .localizationConflict)
            }

            if !isFiled {
                plan.add(.localization(localization.name, localization), undoneBy: .localization(localization.name, nil))
            }
        }

        if let name = insertion.assetName, var baseKey = insertion.assetBaseKey {
            if let filed = store.facet(named: name) {
                guard format.key(filed.key)[.identifier] == key[.identifier] else { throw EditError(key, .nameInUse) }
            }
            else {
                // Two names on one identifier would file the rendition under whichever came first
                guard !catalog.facets.contains(where: { $0.identifier == key[.identifier] }) else {
                    throw EditError(key, .identifierInUse)
                }

                baseKey[.identifier] = key[.identifier]
                plan.add(.facet(name, FacetEntry(key: format.tokens(baseKey), hotSpot: insertion.hotSpot)))
            }
        }

        plan.add(.record(format.stored(key), record))
        if catalog.renditions[key] == nil {
            addRenditionCount(catalog.header.renditionCount + 1, to: &plan)
        }

        return plan
    }

    // Nil when the table has the name or the identifier paired with something else
    private static func files(_ row: NamedIdentifier, among table: [NamedIdentifier]) -> Bool? {
        for filed in table {
            if filed == row { return true }
            if filed.name == row.name || filed.identifier == row.identifier { return nil }
        }

        return false
    }


    // MARK: - Names

    private func renameAsset(_ name: String, to newName: String) throws(EditError) -> Plan {
        guard store.facet(named: name) != nil else { throw EditError(.nameNotFound) }
        guard name != newName else { return Plan() }

        // A stack's parts are only its own by being named after it
        var renames = [name: newName]
        if catalog.renditions(named: name).contains(where: { $0.kind == .layerStack }) {
            for facet in catalog.facets where Catalog.isPart(facet.name, ofStack: name) {
                renames[facet.name] = newName + facet.name.dropFirst(name.count)
            }
        }

        var plan = Plan()
        for (old, new) in renames.sorted(by: { $0.key < $1.key }) {
            guard let entry = store.facet(named: old) else { continue }
            guard store.facet(named: new) == nil else { throw EditError(.nameInUse) }

            plan.add(.facet(new, entry))
            plan.add(.facet(old, nil))
        }

        // A group's members, a gradient's stops and a layer's fill are held by name, so the old one would dangle
        let kinds = NameContentCodec.kinds + NamedColorGradientCodec.kinds + LayerStackCodec.kinds
        for referrer in kinds.flatMap({ catalog.renditions(of: $0) }) {
            guard let content = try? catalog.content(of: referrer.key),
                  let renamed = Self.renaming(renames, in: content)
                    else { continue }

            let cascade = try setContent(renamed, of: referrer.key)
            plan.steps += cascade.steps
            plan.invalidates += cascade.invalidates
        }

        return plan
    }

    // Nil when the content holds none of the names
    private static func renaming(_ renames: [String: String], in content: RenditionContent) -> RenditionContent? {
        func renamed(_ name: String?) -> String? { name.flatMap { renames[$0] } ?? name }

        switch content {
            case .nameContent(let names):
                let renamed = names.map { renames[$0] ?? $0 }

                return renamed == names ? nil : .nameContent(names: renamed)

            case .namedColorGradient(var gradient):
                let stops = gradient.colorStops
                for index in stops.indices {
                    gradient.colorStops[index].name = renamed(stops[index].name)
                }

                return gradient.colorStops == stops ? nil : .namedColorGradient(gradient)

            case .layerStack(var stack):
                let layers = stack.layers
                for index in layers.indices {
                    stack.layers[index].gradientOrColorName = renamed(layers[index].gradientOrColorName)
                    stack.layers[index].colorName = renamed(layers[index].colorName)
                }

                return stack.layers == layers ? nil : .layerStack(stack)

            default:
                return nil
        }
    }

}
