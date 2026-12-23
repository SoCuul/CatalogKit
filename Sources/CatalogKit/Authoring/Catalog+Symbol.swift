import CoreGraphics
import Foundation

extension Catalog {

    /// Replaces `variant`'s artwork with the symbol in `compiled`, as one undoable step.
    ///
    /// The grid takes the new symbol's shape, and every cell keeps `variant`'s traits, so a localized or right-to-left variant stays one.
    /// Existing raster copies are redrawn.
    ///
    /// - Parameters:
    ///   - variant: One of ``symbolVariants``.
    ///   - compiled: The symbol as ``AssetCompiler/compileSymbol(_:as:matching:)`` built it, under `variant`'s name.
    ///
    /// - Throws: ``AuthoringError/symbolNotFound`` when `compiled` holds no symbol, or ``AuthoringError/edit(_:)`` when an edit fails.
    ///   The catalog is left unchanged.
    public func replaceSymbol(_ variant: SymbolVariant, with compiled: Catalog) throws(AuthoringError) {
        guard let source = compiled.symbolVariants.first else { throw .symbolNotFound }

        var incoming: [(source: RenditionKey, key: RenditionKey)] = []
        for cell in source.cells {
            var key = variant.traits
            key[.glyphWeight] = cell.key[.glyphWeight]
            key[.glyphSize] = cell.key[.glyphSize]
            incoming.append((cell.key, key))
        }

        let outgoing = variant.cells.filter { cell in !incoming.contains { $0.key == cell.key } }
        let fallbacks = redrawnFallbacks(of: variant, from: compiled)

        do {
            try edit("Replace Symbol") { transaction in
                for cell in outgoing {
                    transaction.remove(cell.key)
                }

                for cell in incoming {
                    transaction.insert(cell.source, from: compiled, as: cell.key)
                }

                for fallback in fallbacks {
                    transaction.setContent(.image(fallback.image), of: fallback.key)
                }
            }
        }
        catch {
            throw .edit(error)
        }
    }

    private func redrawnFallbacks(
        of variant: SymbolVariant,
        from compiled: Catalog
    ) -> [(key: RenditionKey, image: CGImage)] {
        var images: [[UInt16]: CGImage] = [:]
        for rendition in compiled.renditions where Self.isFallback(rendition) {
            let slot = Self.fallbackSlot(rendition.key)
            guard images[slot] == nil, let image = (try? compiled.content(of: rendition.key))?.rasterImage else {
                continue
            }

            images[slot] = image
        }

        let traits = Self.fallbackTraits(variant.traits)
        var redrawn: [(key: RenditionKey, image: CGImage)] = []
        for rendition in renditions(named: variant.name) where Self.isFallback(rendition) {
            guard Self.fallbackTraits(rendition.key) == traits,
                  let image = images[Self.fallbackSlot(rendition.key)]
                    else { continue }

            redrawn.append((rendition.key, image))
        }

        return redrawn
    }

    private static func isFallback(_ rendition: Rendition) -> Bool {
        rendition.kind.isImageLike || rendition.kind == .internalLink
    }

    private static func fallbackTraits(_ key: RenditionKey) -> RenditionKey {
        var traits = SymbolVariant.traits(of: key)
        traits[.part] = 0
        traits[.scale] = 0
        traits[.dimension2] = 0

        return traits
    }

    private static func fallbackSlot(_ key: RenditionKey) -> [UInt16] {
        // dimension2 picks which point size a copy is drawn at
        [key[.glyphWeight], key[.glyphSize], key[.scale], key[.dimension2]]
    }

}
