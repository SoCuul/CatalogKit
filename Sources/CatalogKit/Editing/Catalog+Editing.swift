import CoreGraphics
import Foundation

extension Catalog {

    /// What one edit, undo or redo changed, for whoever shows the catalog.
    public struct Changes: Equatable, Sendable {

        /// The items that were added, rewritten or renamed, and those drawn from one that was.
        public var updated: Set<CatalogItem.ID> = []

        public var removed: Set<CatalogItem.ID> = []

        /// Whether the catalog's globals were set or removed.
        public var globalsChanged = false

        public var isEmpty: Bool { updated.isEmpty && removed.isEmpty && !globalsChanged }

        // Once removed, a rendition's name is the only way to tell who drew it
        var removedNames: Set<String> = []

        mutating func formUnion(_ other: Changes) {
            updated.formUnion(other.updated)
            removed.formUnion(other.removed)
            removedNames.formUnion(other.removedNames)
            globalsChanged = globalsChanged || other.globalsChanged

            // What a later write brought back or took out again
            updated.subtract(other.removed)
            removed.subtract(other.updated)
        }
    }

    /// Makes every edit `body` asks for, as one undo step and one call to ``onChange``.
    ///
    /// The edits land on a private copy of the catalog, and reach its file with ``save()``.
    ///
    /// - Parameters:
    ///   - actionName: What the undo is called in a menu. Eg: Replace Content
    ///   - body: Asks for the edits on the transaction it's handed.
    ///
    /// - Throws: ``EditError`` for the first edit that can't be made, leaving the catalog as it was before the call.
    public func edit(_ actionName: String? = nil, _ body: (inout Transaction) -> Void) throws(EditError) {
        var transaction = Transaction()
        body(&transaction)

        guard !transaction.operations.isEmpty else { return }
        guard !isReadOnly else { throw EditError(.readOnlyCatalog) }

        let store = try editingCopy()
        var journal = UndoJournal()
        var changes = Changes()
        var redrawn: [StoreWrite] = []

        do throws(EditError) {
            for operation in transaction.operations {
                let first = journal.entries.count
                changes.formUnion(try apply(operation, to: store, &journal))

                // What a rename rewrites draws as it did, so nothing baked from it has gone stale
                if case .renameAsset = operation { continue }

                redrawn += journal.entries[first...].map(\.write)
            }
        }
        catch {
            _ = absorb(journal.revert(on: store).writes)
            throw error
        }

        // Every operation asked for what the catalog already holds
        guard !journal.entries.isEmpty else { return }

        changes.formUnion(rebakeComposites(after: redrawn, removing: changes.removedNames, on: store, &journal))
        addDependents(to: &changes)
        finish(journal, changes, actionName)
    }

    private func editingCopy() throws(EditError) -> WorkingCopy {
        if let workingCopy { return workingCopy }

        guard let copy = try? WorkingCopy(copying: url) else { throw EditError(.failedToWrite) }

        workingCopy = copy
        return copy
    }

    private func apply(
        _ operation: Transaction.Operation,
        to store: WorkingCopy,
        _ journal: inout UndoJournal
    ) throws(EditError) -> Changes {
        let plan = try RecordWriter(catalog: self, store: store).plan(for: operation)
        let first = journal.entries.count

        for step in plan.steps {
            hasUncompactedWrites = true
            guard journal.commit(step.write, undoneBy: step.inverse, to: store) else {
                throw EditError(.failedToWrite)
            }
        }

        // Absorbed now, so the next operation plans against what this one left
        var changes = absorb(journal.entries[first...].map(\.write))
        for key in plan.invalidates {
            changes.updated.insert(.rendition(key))
        }

        return changes
    }

    private func finish(_ journal: UndoJournal, _ changes: Changes, _ actionName: String?) {
        isDirty = true

        if let undoManager {
            undoManager.registerUndo(withTarget: self) { $0.revert(journal, actionName) }
            if let actionName {
                undoManager.setActionName(actionName)
            }
        }

        onChange?(changes)
    }

    private func revert(_ journal: UndoJournal, _ actionName: String?) {
        guard let workingCopy else { return }

        hasUncompactedWrites = true
        let redo = journal.revert(on: workingCopy)

        var changes = absorb(redo.writes)
        addDependents(to: &changes)
        finish(redo, changes, actionName)
    }

}


// MARK: - Model

extension Catalog {

    private func absorb(_ writes: [StoreWrite]) -> Changes {
        var changes = Changes()
        var written: [RenditionKey] = []
        var refiled: Set<UInt16> = []

        for write in writes {
            switch write {
                case .record(let tokens, _):
                    let key = keyFormat.key(tokens)
                    if !written.contains(key) {
                        written.append(key)
                    }

                case .facet(let name, let entry):
                    refiled.formUnion(file(entry, under: name))

                case .themeColor(let id, let color?):
                    themeColors.set(color, forKey: id)
                    changes.updated.insert(.themeColor(id))

                case .themeColor(let id, nil):
                    themeColors.remove(id)
                    changes.removed.insert(.themeColor(id))

                case .themeFont(let selector, let font?):
                    themeFonts.set(font, forKey: selector)
                    changes.updated.insert(.themeFont(selector: selector))

                case .themeFont(let selector, nil):
                    themeFonts.remove(selector)
                    changes.removed.insert(.themeFont(selector: selector))

                case .themeFontSize(let selector, let size?):
                    themeFontSizes.set(size, forKey: selector)
                    changes.updated.insert(.themeFontSize(selector: selector))

                case .themeFontSize(let selector, nil):
                    themeFontSizes.remove(selector)
                    changes.removed.insert(.themeFontSize(selector: selector))

                case .appearance(_, let appearance?):
                    if !appearances.contains(appearance) {
                        appearances.append(appearance)
                    }

                case .appearance(let name, nil):
                    appearances.removeAll { $0.name == name }

                case .localization(_, let localization?):
                    if !localizations.contains(localization) {
                        localizations.append(localization)
                    }

                case .localization(let name, nil):
                    localizations.removeAll { $0.name == name }

                case .renditionCount(let count):
                    header.renditionCount = count

                case .globals(let newGlobals):
                    globals = newGlobals
                    changes.globalsChanged = true
            }
        }

        // Read from the store rather than the writes, so a key written twice lands as it ended
        for key in written {
            let name = renditions[key]?.name

            if list(key) {
                changes.updated.insert(.rendition(key))
            }
            else {
                changes.removed.insert(.rendition(key))
                if let name {
                    changes.removedNames.insert(name)
                }
            }
        }

        // A link is listed by what it points at, which may have just come or gone.
        // Found before any is listed again, since listing one drops the index the next lookup would rebuild.
        let links = written.flatMap { referrers(of: $0) }.filter { $0.kind.isLink && !written.contains($0.key) }
        for link in links where list(link.key) {
            changes.updated.insert(.rendition(link.key))
        }

        for identifier in refiled {
            let name = facets.first { $0.identifier == identifier }?.name
            for var rendition in renditions(withIdentifier: identifier) where rendition.assetName != name {
                rendition.assetName = name
                renditions.set(rendition, forKey: rendition.key)
                changes.updated.insert(.rendition(rendition.key))
            }
        }

        return changes
    }

    private func list(_ key: RenditionKey) -> Bool {
        guard let record = record(of: key) else {
            renditions.remove(key)
            return false
        }

        let target = Self.linkTarget(of: record, keyFormat)
        setRendition(Self.rendition(
            key,
            record,
            keyFormat,
            assetName: facets.first { $0.identifier == key[.identifier] }?.name,
            linkTargetLayout: target.flatMap { renditions[$0]?.payloadInfo.layout }
        ))
        return true
    }

    private func file(_ entry: FacetEntry?, under name: String) -> [UInt16] {
        var identifiers: [UInt16] = []
        let position = facets.firstIndex { $0.name == name }
        if let position, let identifier = facets[position].identifier {
            identifiers.append(identifier)
        }

        guard let entry else {
            if let position {
                facets.remove(at: position)
            }
            return identifiers
        }

        let facet = Self.facet(named: name, baseKey: keyFormat.key(entry.key), hotSpot: entry.hotSpot, keyFormat)
        if let identifier = facet.identifier {
            identifiers.append(identifier)
        }

        if let position {
            facets[position] = facet
        }
        else {
            facets.append(facet)
        }

        return identifiers
    }

}


// MARK: - Dependents

extension Catalog {

    /// Finds every rendition drawn from one of `keys`, directly or through another.
    ///
    /// That's the layer stack over a layer or filled with a color, the image packed from a sheet, the gradient naming a color,
    /// the submesh drawn through a mesh, and the texture read through its slices.
    ///
    /// - Parameters:
    ///   - keys: Keys rather than renditions, so a removal can be followed too.
    ///   - names: What removed renditions were named, since a group, a stop and a layer's fill hold a name and no key.
    public func dependents(of keys: some Sequence<RenditionKey>, named names: [String] = []) -> [Rendition] {
        var seen = Set(keys)
        var frontier = Array(seen)
        var names = Set(names)
        var dependents: [Rendition] = []

        // A name given with no rendition left to ask may have been a fill
        var fills = names

        // Matched by name, which is all a stop, a name list or a layer's fill holds
        let byName = renditions(of: .namedColorGradient) + renditions(of: .nameContent) + renditions(of: .recognitionGroup)
        let stacks = renditions(of: .layerStack)

        while !frontier.isEmpty {
            let reached = frontier.compactMap { renditions[$0] }
            names.formUnion(reached.map(\.name))
            fills.formUnion(reached.filter(\.kind.isFill).map(\.name))

            var next: [Rendition] = []
            for key in frontier {
                next += referrers(of: key).filter { referrer in
                    referrer.kind != .layerStack || renditions[key] == nil || layerStack(referrer.key, draws: key)
                }

                if key.part == .multisizeImagePart {
                    next += renditions(withIdentifier: key[.identifier]).filter { $0.kind == .multisizeImageSet }
                }

                // A submesh draws through its mesh's vertices, and shares the mesh's index
                if key.part == .modelMesh {
                    next += renditions(withIdentifier: key[.identifier]).filter { submesh in
                        submesh.key.part == .modelSubMesh && submesh.key[.dimension1] == key[.dimension1]
                    }
                }

                // A slice is read through its texture, and the texture shows its first slice
                if key.element == .texture {
                    next += renditions(withIdentifier: key[.identifier]).filter { isTextureSlice($0.key, of: key) }
                }
            }
            next += byName.filter { namesDrawn(by: $0).contains(where: names.contains) }
            if !fills.isEmpty {
                next += stacks.filter { stack in
                    layers(of: stack.key).contains { $0.fillName.map(fills.contains) ?? false }
                }
            }

            frontier = []
            for rendition in next where seen.insert(rendition.key).inserted {
                dependents.append(rendition)
                frontier.append(rendition.key)
            }
        }

        return dependents
    }

    // A layer leaves the appearance for its stack to fill in, so another appearance draws another variant
    private func layerStack(_ stack: RenditionKey, draws key: RenditionKey) -> Bool {
        layers(of: stack).contains { targets(of: $0, in: stack).content?.isVariant(of: key) ?? false }
    }

    // A slice is filed under its texture's key, with the artwork part and its level as dimension2
    private func isTextureSlice(_ key: RenditionKey, of other: RenditionKey) -> Bool {
        guard (key.part == .artworkImage) != (other.part == .artworkImage) else { return false }

        var key = key, other = other
        for attribute in [RenditionKey.Attribute.part, .dimension2] {
            key[attribute] = 0
            other[attribute] = 0
        }

        return key == other
    }

    private func namesDrawn(by rendition: Rendition) -> [String] {
        switch try? content(of: rendition.key) {
            case .namedColorGradient(let gradient): return gradient.colorStops.compactMap(\.name)
            case .nameContent(let names): return names
            default: return []
        }
    }

    private func addDependents(to changes: inout Changes) {
        var keys: [RenditionKey] = []
        for case .rendition(let key) in changes.updated.union(changes.removed) {
            keys.append(key)
        }

        let drawn = dependents(of: keys, named: Array(changes.removedNames))
        for dependent in drawn where !changes.removed.contains(.rendition(dependent.key)) {
            changes.updated.insert(.rendition(dependent.key))
        }
    }

    private func rebakeComposites(
        after writes: [StoreWrite],
        removing names: Set<String>,
        on store: WorkingCopy,
        _ journal: inout UndoJournal
    ) -> Changes {
        var written: [RenditionKey] = []
        for case .record(let tokens, _) in writes {
            written.append(keyFormat.key(tokens))
        }

        var stacks = written.filter { renditions[$0]?.kind == .layerStack }
        stacks += dependents(of: written, named: Array(names)).filter { $0.kind == .layerStack }.map(\.key)

        var changes = Changes()
        for stack in stacks {
            for baked in bakedImages(of: stack) where !written.contains(baked.key) {
                guard let image = CompositeBaker(catalog: self).image(for: baked, of: stack),
                      let rebaked = try? apply(.setContent(.image(image), baked.key), to: store, &journal)
                        else { continue }

                changes.formUnion(rebaked)
            }
        }

        return changes
    }

}


// MARK: - Saving

extension Catalog {

    /// Writes the catalog over the file it was opened from.
    ///
    /// - Throws: ``CatalogError/unableToSave(_:)``.
    public func save() throws(CatalogError) {
        try save(to: url)
    }

    /// Writes the catalog to `destination`, which becomes its URL.
    ///
    /// - Throws: ``CatalogError/unableToSave(_:)``.
    public func save(to destination: URL) throws(CatalogError) {
        try write(to: destination)

        url = destination
        isDirty = false
    }

    /// Writes a copy of the catalog as it is now to `destination`, keeping its own URL.
    ///
    /// > Note: An asset the edits left with no renditions is dropped from ``assets`` as it's written.
    ///
    /// - Throws: ``CatalogError/unableToSave(_:)``, naming `destination` or the catalog's private copy when the edits couldn't be written into it.
    public func write(to destination: URL) throws(CatalogError) {
        guard let workingCopy else {
            if destination.standardizedFileURL != url.standardizedFileURL {
                try WorkingCopy.copy(url, to: destination)
            }
            return
        }

        pruneUnusedNames(in: workingCopy)
        try compactWorkingCopy()
        try verifyNamesSurvived(in: workingCopy)
        try WorkingCopy.copy(workingCopy.url, to: destination)
    }

    private func pruneUnusedNames(in workingCopy: WorkingCopy) {
        for asset in assets where asset.renditions.isEmpty {
            guard workingCopy.apply(.facet(asset.name, nil)) else { continue }

            hasUncompactedWrites = true
            _ = file(nil, under: asset.name)
        }
    }

    // A name CoreUI dropped in compacting would leave its renditions unreachable by lookup
    private func verifyNamesSurvived(in workingCopy: WorkingCopy) throws(CatalogError) {
        // Only the keys and the name table are read, since decoding every record again doubles a large catalog's save
        guard let reader = try? TableReader(url: workingCopy.url),
              let keys = try? reader.renditionKeys(),
              let names = try? reader.facets()
                else { throw .unableToSave(workingCopy.url) }

        let written = Set(keys.map(keyFormat.key))
        let namesByIdentifier = Self.assetNames(Self.facets(names, keyFormat))
        for rendition in renditions where rendition.assetName != nil {
            guard written.contains(rendition.key),
                  namesByIdentifier[rendition.key[.identifier]] == rendition.assetName
                    else { throw .unableToSave(workingCopy.url) }
        }
    }

}
