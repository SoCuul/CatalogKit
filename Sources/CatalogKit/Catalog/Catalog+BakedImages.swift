import CoreGraphics

extension Catalog {

    static let radiosityMargin: CGFloat = 80

    /// Finds the image the stack under `stack` is shown as.
    ///
    /// - Returns: A plain stack's flattened composite, or the closest of a layered icon's renders.
    public func flattenedImage(of stack: RenditionKey) -> Rendition? {
        guard let (rendition, content) = layerStack(at: stack) else { return nil }

        return bestBakedImage(of: rendition, canvas: content.size) { $0.key.part == .flattenedImage }
            ?? bestBakedImage(of: rendition, canvas: content.size) { isIconRender($0, of: stack) }
    }

    /// Finds the radiosity glow of the plain stack under `stack`.
    public func radiosityImage(of stack: RenditionKey) -> Rendition? {
        guard let (rendition, content) = layerStack(at: stack) else { return nil }

        let canvas = CGSize(
            width: content.size.width + Self.radiosityMargin,
            height: content.size.height + Self.radiosityMargin
        )
        return bestBakedImage(of: rendition, canvas: canvas) { $0.key.part == .radiosityImage }
    }

    /// Lists every image baked from the stack under `stack`, at each scale, idiom and size.
    ///
    /// A plain stack only claims the images measuring its own canvas.
    /// A layered icon's renders are told apart by appearance instead, so every one of them comes back.
    public func bakedImages(of stack: RenditionKey) -> [Rendition] {
        guard let (rendition, content) = layerStack(at: stack) else { return [] }

        let candidates = bakedCandidates(of: rendition)
        guard !content.isLayeredIcon else {
            return candidates.filter { isIconRender($0, of: stack) }
        }

        return candidates.filter { candidate in
            let margin: CGFloat
            switch candidate.key.part {
                case .flattenedImage: margin = 0
                case .radiosityImage: margin = Self.radiosityMargin
                default: return false
            }

            let scale = CGFloat(candidate.key[.scale])
            return CGFloat(candidate.payloadInfo.pixelWidth) == (content.size.width + margin) * scale
                && CGFloat(candidate.payloadInfo.pixelHeight) == (content.size.height + margin) * scale
        }
    }

    func layerStack(at key: RenditionKey) -> (rendition: Rendition, content: RenditionLayerStack)? {
        guard let rendition = renditions[key],
              case .layerStack(let content) = try? content(of: key)
                else { return nil }

        return (rendition, content)
    }

    private func bakedCandidates(of stack: Rendition) -> [Rendition] {
        renditions(withIdentifier: stack.key[.identifier]).filter {
            // A small size can be packed into an atlas
            [.image, .icon, .packedImage].contains($0.kind)
                && $0.name == stack.name
                && $0.key[.element] == stack.key[.element]
        }
    }

    private func isIconRender(_ candidate: Rendition, of stack: RenditionKey) -> Bool {
        [.icon, .packedImage].contains(candidate.kind) && candidate.key[.part] != stack[.part]
    }

    // There's one per appearance at many sizes, so the first match may be a thumbnail
    private func bestBakedImage(
        of stack: Rendition,
        canvas: CGSize,
        where isCandidate: (Rendition) -> Bool
    ) -> Rendition? {
        var best: (rendition: Rendition, rank: (Int, Int, Int))?
        for candidate in bakedCandidates(of: stack) where isCandidate(candidate) {
            let info = candidate.payloadInfo
            let rank = (
                fits(info, canvas) ? 1 : 0,
                candidate.key.proximity(to: stack.key),
                info.pixelWidth * info.pixelHeight
            )
            if best == nil || rank > best!.rank {
                best = (candidate, rank)
            }
        }

        return best?.rendition
    }

    // A whole-scale canvas match tells a stack's own composite from a namesake's
    private func fits(_ image: Rendition.PayloadInfo, _ canvas: CGSize) -> Bool {
        guard canvas.width > 0, canvas.height > 0 else { return false }

        let scale = Double(image.pixelWidth) / canvas.width
        return scale >= 1 && scale <= 4 && scale == scale.rounded()
            && Double(image.pixelHeight) == canvas.height * scale
    }

}
