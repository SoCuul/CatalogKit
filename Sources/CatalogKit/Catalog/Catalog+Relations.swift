extension Catalog {

    // MARK: - Links

    /// Walks the internal link under `key` to its end.
    ///
    /// A hop back to something already walked ends the path, since nothing in the format forbids a cycle.
    ///
    /// - Returns: Every rendition the link passes through, its immediate target first.
    ///   Empty when `key` isn't a bare link, and cut short where a hop names nothing in this catalog.
    public func linkPath(of key: RenditionKey) -> [Rendition] {
        var path: [Rendition] = []
        var seen: Set<RenditionKey> = [key]
        var current = renditions[key]

        while let link = current, link.kind == .internalLink {
            guard let reference = link.references.first,
                  let next = renditions[reference],
                  seen.insert(next.key).inserted
                    else { break }

            path.append(next)
            current = next
        }

        return path
    }

    /// Follows the bare link under `key` to the rendition it stands in for, through any links in between.
    ///
    /// - Returns: Nil when `key` isn't a bare link and when the path ends on another link.
    public func linkTarget(of key: RenditionKey) -> Rendition? {
        guard let target = linkPath(of: key).last, target.kind != .internalLink else { return nil }

        return target
    }


    // MARK: - Multisize Members

    /// Lists the renditions the multisize image set under `set` stands for, across every entry.
    ///
    /// A set is an index and nothing else:
    /// its images are separate renditions sharing its identifier under ``RenditionKey/Part/multisizeImagePart``.
    public func multisizeMembers(of set: RenditionKey) -> [Rendition] {
        renditions(withIdentifier: set[.identifier]).filter { $0.key.part == .multisizeImagePart }
    }

    /// Lists the renditions one entry of a multisize set stands for.
    ///
    /// They're joined by ``RenditionKey/Attribute/dimension2`` matching ``MultisizeImageSetEntry/index``.
    /// Several can answer to one index, as scale, idiom, gamut or appearance variants of that one size.
    public func multisizeMembers(of set: RenditionKey, at index: Int) -> [Rendition] {
        multisizeMembers(of: set).filter { Int($0.key[.dimension2]) == index }
    }


    // MARK: - Cursors

    /// Finds the cursors that name the rendition under `key`.
    ///
    /// A cursor is an asset filed under ``RenditionKey/Element/cursors``, or any other with a ``Asset/hotSpot``.
    ///
    /// A ProKit catalog names a cursor by an asset's ``Asset/baseKey`` alone.
    /// Such an asset has no ``Asset/renditions`` of its own, and names the cursor in every look.
    public func cursors(naming key: RenditionKey) -> [Asset] {
        guard keyFormat.isProKit else {
            return assets.filter { asset in
                (asset.baseKey.element == .cursors || asset.hotSpot != .zero) && asset.renditions.contains { $0.key == key }
            }
        }

        // The first cursor is dimension 0, which a whole-key match reads as unset
        let naming: [RenditionKey.Attribute] = [.element, .part, .dimension1, .dimension2]

        return assets.filter { asset in
            asset.renditions.isEmpty && naming.allSatisfy { key[$0] == asset.baseKey[$0] }
        }
    }


    // MARK: - Layer Stacks

    /// Finds every layer stack drawing the rendition under `key`: as a layer, a fill, or one of the images baked beside it.
    public func layerStacks(using key: RenditionKey) -> [Rendition] {
        guard let rendition = renditions[key] else { return [] }

        var stacks = referrers(of: key).filter { $0.kind == .layerStack }

        for stack in renditions(of: .layerStack) where !stacks.contains(stack) {
            if stack.name == rendition.name, bakedImages(of: stack.key).contains(rendition) {
                stacks.append(stack)
            }
            else if rendition.kind.isFill, layers(of: stack.key).contains(where: { $0.fillName == rendition.name }) {
                stacks.append(stack)
            }
        }

        return stacks
    }

    /// Finds the distance fields a solid layer stack draws the artwork under `key` through.
    ///
    /// A non-empty answer means the artwork isn't what renders.
    /// Only the authoring tool writes these, so they keep the old shape after the artwork is replaced.
    public func solidLayerTextures(drawing key: RenditionKey) -> [Rendition] {
        var textures: [Rendition] = []

        for stack in referrers(of: key) where stack.payloadInfo.layout == .solidLayerStack {
            for layer in layers(of: stack.key) {
                let targets = targets(of: layer, in: stack.key)
                guard targets.content == key else { continue }

                for texture in [targets.edgeTexture, targets.gradientTexture] {
                    guard let texture, let rendition = renditions[texture], !textures.contains(rendition) else { continue }

                    textures.append(rendition)
                }
            }
        }

        return textures
    }

    func layers(of stack: RenditionKey) -> [RenditionLayerReference] {
        layerStack(at: stack)?.content.layers ?? []
    }

}
