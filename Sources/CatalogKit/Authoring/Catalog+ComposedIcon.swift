import CoreGraphics
import Foundation

extension Catalog {

    /// Replaces the layered icon `name` with the one in `compiled`, as one undoable step.
    ///
    /// Each of the icon's renditions is replaced by its counterpart in `compiled`, or removed.
    /// The flattened images keep this catalog's sizes.
    ///
    /// - Parameters:
    ///   - name: The icon's asset name, such as `AppIcon`.
    ///   - compiled: The icon as ``AssetCompiler/compileComposedIcon(_:as:matching:)`` built it, under the same name.
    ///
    /// - Throws: ``AuthoringError/composedIconSlotMissing(_:)`` when the new icon packs a rendition the old one has no image for,
    ///   or ``AuthoringError/edit(_:)`` when an edit fails.
    ///   The catalog is left unchanged.
    public func replaceComposedIcon(named name: String, with compiled: Catalog) throws(AuthoringError) {
        let outgoing = renditions.filter { Self.belongs($0, toIcon: name) && !Self.isFlattened($0, ofIcon: name) }
        let compiledIcon = compiled.renditions.filter {
            Self.belongs($0, toIcon: name) && !Self.isFlattened($0, ofIcon: name)
        }
        let flattened = flattenedImages(ofIcon: name, from: compiled)
        let moves = identifierMoves(for: compiledIcon, replacing: outgoing)

        var incoming: [(rendition: Rendition, key: RenditionKey)] = []
        for rendition in compiledIcon {
            var key = rendition.key
            key[.identifier] = moves[key[.identifier]] ?? key[.identifier]
            incoming.append((rendition, key))
        }

        // A packed image's pixels replace the old icon's image at the same key, so the old icon needs an image there
        for (rendition, key) in incoming where rendition.kind == .packedImage || rendition.kind == .internalLink {
            guard outgoing.first(where: { $0.key == key })?.kind.isImageLike == true else {
                throw .composedIconSlotMissing(key)
            }
        }

        var contents: [RenditionKey: RenditionContent] = [:]
        for (rendition, key) in incoming {
            guard let content = try? compiled.content(of: rendition.key) else { continue }

            switch content {
                case .packedImage(let link):
                    contents[key] = .image(link.image)
                case .layerStack(var stack):
                    guard Self.repoint(&stack, following: moves) else { continue }

                    contents[key] = .layerStack(stack)
                default:
                    continue
            }
        }

        do {
            try edit("Replace Composer Icon") { transaction in
                for rendition in outgoing where !incoming.contains(where: { $0.key == rendition.key }) {
                    transaction.remove(rendition.key)
                }

                for (rendition, key) in incoming {
                    if case .image = contents[key] { continue }

                    transaction.insert(rendition.key, from: compiled, as: key)
                }

                for (key, content) in contents {
                    transaction.setContent(content, of: key)
                }

                for slot in flattened {
                    transaction.setContent(.image(slot.image), of: slot.key)
                }
            }
        }
        catch {
            throw .edit(error)
        }
    }

    private static func belongs(_ rendition: Rendition, toIcon name: String) -> Bool {
        rendition.name == name || isPart(rendition.name, ofStack: name)
    }

    static func isPart(_ name: String, ofStack stack: String) -> Bool {
        name.hasPrefix(stack + "/") || name.hasPrefix(stack + "_Assets/")
    }

    private static func isFlattened(_ rendition: Rendition, ofIcon name: String) -> Bool {
        guard rendition.name == name else { return false }

        return rendition.kind.isImageLike || rendition.kind == .internalLink || rendition.kind == .multisizeImageSet
    }

    private func flattenedImages(
        ofIcon name: String,
        from compiled: Catalog
    ) -> [(key: RenditionKey, image: CGImage)] {
        var images: [CGImage] = []
        for rendition in compiled.renditions where Self.isFlattened(rendition, ofIcon: name) {
            guard let image = (try? compiled.content(of: rendition.key))?.rasterImage else { continue }

            images.append(image)
        }

        guard let largest = images.max(by: { $0.width < $1.width }) else { return [] }

        var slots: [(key: RenditionKey, image: CGImage)] = []
        for slot in renditions where Self.isFlattened(slot, ofIcon: name) {
            guard let old = (try? content(of: slot.key))?.rasterImage else { continue }

            let sameSize = images.first { $0.width == old.width && $0.height == old.height }
            guard let image = sameSize ?? largest.resampled(to: CGSize(width: old.width, height: old.height)) else {
                continue
            }

            slots.append((slot.key, image))
        }

        return slots
    }

    private func identifierMoves(for incoming: [Rendition], replacing outgoing: [Rendition]) -> [UInt16: UInt16] {
        var filed: [String: UInt16] = [:]
        for rendition in outgoing where filed[rendition.name] == nil {
            filed[rendition.name] = rendition.key[.identifier]
        }

        var compiled: [String: UInt16] = [:]
        for rendition in incoming where compiled[rendition.name] == nil {
            compiled[rendition.name] = rendition.key[.identifier]
        }

        var taken = Set(renditions.map { $0.key[.identifier] })
        var moves: [UInt16: UInt16] = [:]

        for (name, identifier) in compiled.sorted(by: { $0.key < $1.key }) {
            if let existing = filed[name] {
                if existing != identifier { moves[identifier] = existing }
                continue
            }

            var free = identifier
            while taken.contains(free) {
                free = free % UInt16.max + 1
            }

            taken.insert(free)
            if free != identifier { moves[identifier] = free }
        }

        return moves
    }

    private static func repoint(_ stack: inout RenditionLayerStack, following moves: [UInt16: UInt16]) -> Bool {
        var repointed = false
        for index in stack.layers.indices {
            guard let identifier = stack.layers[index].referenceKey?[.identifier],
                  let moved = moves[identifier]
                    else { continue }

            stack.layers[index].referenceKey?[.identifier] = moved
            repointed = true
        }

        return repointed
    }

}
