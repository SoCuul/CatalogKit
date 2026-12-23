/// What one layer of a stack lands on in its catalog.
public struct LayerTargets: Hashable, Sendable {

    /// The rendition holding the layer's content.
    public var content: RenditionKey?

    /// The color or gradient that fills the layer.
    public var fill: RenditionKey?

    /// A solid stack layer's signed distance field.
    ///
    /// The layer's shape is stored as this and ``gradientTexture`` rather than as its artwork.
    public var edgeTexture: RenditionKey?

    /// The gradient of a solid stack layer's signed distance field.
    public var gradientTexture: RenditionKey?

}


extension Catalog {

    private enum SolidTextureChannel: UInt16 {
        case edge = 1
        case gradient = 2
    }


    // MARK: -

    /// Finds what `layer` lands on, as a layer of the stack under `stack`.
    ///
    /// A layer names its content by element, part and identifier and leaves the variant attributes unset,
    /// so the answer is the variant closest to the stack's own.
    public func targets(of layer: RenditionLayerReference, in stack: RenditionKey) -> LayerTargets {
        var targets = LayerTargets()

        if let reference = layer.referenceKey {
            targets.content = layerContent(for: reference, near: stack)?.key

            if renditions[stack]?.payloadInfo.layout == .solidLayerStack {
                targets.edgeTexture = solidTexture(.edge, of: reference, near: stack)
                targets.gradientTexture = solidTexture(.gradient, of: reference, near: stack)
            }
        }
        if let name = layer.fillName {
            targets.fill = fill(named: name)?.key
        }

        return targets
    }

    /// Finds which of a layered icon's layers IconRendering takes as the chiclet.
    ///
    /// An icon with no such layer renders with no background.
    ///
    /// - Returns: 0 when the first layer lands on a fill, and nil otherwise.
    public func chicletIndex(of stack: RenditionLayerStack) -> Int? {
        guard stack.kind == .iconStack,
              let reference = stack.layers.first?.referenceKey,
              let content = layerCandidates(for: reference).first,
              content.kind.isFill
                else { return nil }

        return 0
    }

    func layerContent(for reference: RenditionKey, near stackKey: RenditionKey) -> Rendition? {
        var best: (rendition: Rendition, score: Int)?
        for candidate in layerCandidates(for: reference) {
            let score = score(candidate, for: reference, near: stackKey)
            if best == nil || score > best!.score {
                best = (candidate, score)
            }
        }

        return best?.rendition
    }

    func fill(named name: String) -> Rendition? {
        let fills = renditions(named: name).filter(\.kind.isFill)

        return fills.count == 1 ? fills[0] : nil
    }

    private func layerCandidates(for reference: RenditionKey) -> [Rendition] {
        renditions(withIdentifier: reference[.identifier]).filter {
            $0.key[.element] == reference[.element] && $0.key[.part] == reference[.part]
        }
    }

    private func score(_ candidate: Rendition, for reference: RenditionKey, near stackKey: RenditionKey) -> Int {
        guard candidate.key != reference else { return .max }

        var score = candidate.kind.isTexture ? 0 : 1
        for attribute in [RenditionKey.Attribute.scale, .idiom, .appearance, .displayGamut] {
            score = score << 1 | (candidate.key[attribute] == stackKey[attribute] ? 1 : 0)
        }

        return score
    }

    // The textures sit under the texture element and share only the artwork's identifier.
    // The answer is the texture itself, not one of the mip slices filed beside it.
    private func solidTexture(
        _ channel: SolidTextureChannel,
        of artwork: RenditionKey,
        near stackKey: RenditionKey
    ) -> RenditionKey? {
        var best: RenditionKey?
        for candidate in renditions(withIdentifier: artwork[.identifier]) {
            guard candidate.kind == .texture,
                  candidate.key.element == .texture,
                  candidate.key[.dimension1] == channel.rawValue
                    else { continue }

            if best == nil || candidate.key.proximity(to: stackKey) > best!.proximity(to: stackKey) {
                best = candidate.key
            }
        }

        return best
    }

}
