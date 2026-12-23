# Working with symbols

Find the SF Symbols in a catalog, read their artwork, and replace a symbol with one you compile
from a template.

@Metadata {
    @PageImage(purpose: card, source: "symbols-card")
}

## Overview

A catalog stores an SF Symbol as a grid of vector glyphs, with one rendition for each weight and
size the symbol provides. The file doesn't group these renditions, so CatalogKit does. A
``SymbolVariant`` collects the renditions that share a name and a set of traits, and refers to
each one as a cell.

A name can have more than one variant. A symbol with separate artwork for a localization, a
right-to-left layout, or an appearance has a variant for each.

### Find the symbols in a catalog

``Catalog/symbolVariants`` contains every symbol in the catalog, in order by name:

```swift
for variant in catalog.symbolVariants {
    print(variant.name, variant.cells.count)
}

let badges = catalog.symbolVariants.filter { $0.name == "custom.badge" }
```

Most symbols store three cells, one for each of three weights at the small size, and the system
interpolates the others. Some symbols store all 27 combinations of weight and size. To get a
specific cell, subscript the variant with a ``RenditionKey/GlyphWeight-swift.enum`` and a
``RenditionKey/GlyphSize-swift.enum``:

```swift
guard let variant = catalog.symbolVariants.first(where: { $0.name == "custom.badge" }),
      let cell = variant[.regular, .small]
        else { return }

let image = catalog.image(of: cell.key, scale: 4)
```

### Read a cell's artwork

A cell decodes to ``RenditionContent/vectorGlyph(_:format:)``, which contains an ``SVGDocument``
and the ``GlyphFormat`` it's stored in. The document provides the symbol's
``SVGDocument/glyphMetrics``, and the layers the symbol draws in each rendering mode:

```swift
guard case .vectorGlyph(let document, let format) = try catalog.content(of: cell.key) else { return }

print(format, document.canvasSize)

if let metrics = document.glyphMetrics {
    print(metrics.baseline, metrics.capLine, metrics.referencePointSize)
}

for layer in document.symbolLayers(in: .hierarchical) {
    print(layer.name, layer.opacity, layer.shapes.count)
}
```

### Replace a symbol

Replacing a symbol takes three steps. You export the symbol as a template, edit the template in
the SF Symbols app, and compile the edited template back into the catalog.

To export the template, call ``SymbolTemplateExporter/export(_:from:to:)``. For more information
about exporting, see <doc:ExportingContent>.

```swift
let templateURL = folder.appendingPathComponent(variant.name).appendingPathExtension("svg")

try SymbolTemplateExporter.export(variant, from: catalog, to: templateURL)
```

After you edit the template, compile it with ``AssetCompiler/compileSymbol(_:as:matching:)``. The
method runs Xcode's `actool`, so it's asynchronous and requires Xcode to be installed. Pass the
name of the variant you're replacing and the ``Catalog/metadata`` of its catalog, so that the
compiler builds the symbol for the same platform and deployment target. Then pass the compiled
catalog to ``Catalog/replaceSymbol(_:with:)``:

```swift
do {
    let compiled = try await AssetCompiler.compileSymbol(
        templateURL,
        as: variant.name,
        matching: catalog.metadata
    )

    try catalog.replaceSymbol(variant, with: compiled)
}
catch {
    switch error {
        case .compilerUnavailable: promptToInstallXcode()
        case .compilationFailed(let reasons): present(reasons)
        default: present(error.localizedDescription)
    }
}
```

The replacement is a single undoable step. The variant takes on the grid of the new symbol, so a
symbol with three cells can become one with 27. Each new cell keeps the traits of the variant,
so a localized or right-to-left variant remains one. If the catalog also stores
rasterized copies of the symbol, the method redraws them from the new artwork.

Both methods throw an ``AuthoringError``, and a failed replacement leaves the catalog unchanged:

| Error | Cause |
| --- | --- |
| ``AuthoringError/compilerUnavailable`` | Xcode isn't installed. |
| ``AuthoringError/unknownPlatform`` | The metadata is `nil`, or names a platform that `actool` doesn't build for. |
| ``AuthoringError/compilationFailed(_:)`` | The template doesn't validate. The associated string contains the reasons `actool` gave. |
| ``AuthoringError/symbolNotFound`` | The compiled catalog contains no symbol. |
| ``AuthoringError/edit(_:)`` | The catalog refused one of the changes. |

> Important: A ``SymbolVariant`` is a value, so the variant you passed still lists its original
> cells after the replacement. Get the variant from ``Catalog/symbolVariants`` again before you
> use its cells.

### Replace the artwork of a single cell

To change one cell without compiling a template, store an ``SVGDocument`` in it with
``Transaction/setContent(_:of:)``. The cell keeps its glyph metrics unless the document provides
its own.

```swift
let document = try SVGDocument(fileURL: glyphURL)
let format: GlyphFormat = GlyphFormat.binary.isWritable ? .binary : .xml

try catalog.edit("Replace Content") { edit in
    edit.setContent(.vectorGlyph(document, format: format), of: cell.key)
}
```

``GlyphFormat/binary`` is the compact format most symbols use, and writing it requires
macOS 27. Check ``GlyphFormat/isWritable`` to find out whether the current system can write a
format. If it can't, the transaction fails with
``EditError/Reason-swift.enum/binaryGlyphEncoderUnavailable``.

The binary format also can't represent every drawing. Such artwork fails with
``EditError/Reason-swift.enum/binaryGlyphLosesArtwork``, and you can store that artwork as
``GlyphFormat/xml`` instead.
