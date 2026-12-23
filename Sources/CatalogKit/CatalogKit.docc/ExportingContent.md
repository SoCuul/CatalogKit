# Exporting content

Write renditions to files, and convert symbols and layered icons back into documents that design
tools can open.

## Overview

CatalogKit exports content at two levels. A single rendition exports as a file in a format that
fits its content, such as a PNG image, a PDF document, or an SVG drawing. A symbol or a layered
icon, which consists of many renditions, exports as a document that an authoring tool can open:
an SF Symbols template or an Icon Composer bundle.

### Export a rendition to a file

To write a rendition to a specific location, call ``Catalog/export(_:to:)``.
``Catalog/exportFilename(of:)`` provides a filename with the correct extension for the content:

```swift
guard catalog.isExportable(key) else { return }

let fileURL = folder.appendingPathComponent(catalog.exportFilename(of: key))

try catalog.export(key, to: fileURL)
```

Renditions that share a name get the key values that differ among them in the filename, as in
`Icon (2x, Dark).png`.

The file format depends on the rendition's content:

| Content | File |
| --- | --- |
| A bitmap, a packed image, or a texture | A PNG image, or the stored file when the rendition holds a JPEG or HEIF file. |
| A PDF document | The PDF document. |
| An SVG document or a symbol glyph | An SVG document. |
| A 3D model | A USDZ file. |
| A Core Animation archive | The archive. |
| Other data | The data, unchanged. |

Colors, gradients, layer stacks, and renditions that only refer to other renditions don't have a
file format. For these, ``Catalog/isExportable(_:)`` returns `false` and the export methods throw
``RenditionContent/ExportError/unsupported``.

> Warning: ``Catalog/export(_:to:)`` replaces an existing file at the destination, and so do the
> symbol and icon exporters described in this article.

To export into a folder without replacing any of its files, call
``Catalog/export(_:toDirectory:named:)``. The method chooses an unused name and returns the URL
of the file it wrote:

```swift
let written = try catalog.export(key, toDirectory: folder)
print(written.lastPathComponent)
```

### Handle export errors

The export methods throw a ``Catalog/ExportError`` that identifies what went wrong:

```swift
do {
    try catalog.export(key, to: fileURL)
}
catch {
    switch error {
        case .unsupported: print("This rendition has no file form")
        case .failedToEncode: print("The content couldn't be encoded")
        case .failedToWrite(let url): print("Couldn't write", url.path)
    }
}
```

### Get exported data without writing a file

To put a rendition on the pasteboard, or send it somewhere other than a file, call
``Catalog/exportData(of:)``. The method returns the same data that ``Catalog/export(_:to:)``
writes:

```swift
let data = try catalog.exportData(of: key)
let type = catalog.exportFileExtension(of: key).flatMap { UTType(filenameExtension: $0) }
```

### Export on a background thread

Encoding a large image takes time, but a ``Catalog`` can only work on one thread. To move the
encoding to another thread, call ``Catalog/pendingExports(of:)`` on the catalog's thread. The
method decodes each rendition and returns a ``Catalog/PendingExport`` for it, which you can encode
and write from any thread:

```swift
let keys = catalog.renditions(named: "Hero").map(\.key)
let pending = catalog.pendingExports(of: keys).compactMap { try? $0.get() }

DispatchQueue.global(qos: .userInitiated).async {
    for export in pending {
        _ = try? export.write(toDirectory: folder)
    }
}
```

Prefer it to calling ``Catalog/pendingExport(of:)`` once per rendition: renditions that share a
name are told apart once for the whole group.

A pending export also decodes the rendition only once. Calling ``Catalog/isExportable(_:)`` and
then ``Catalog/export(_:to:)`` decodes it twice.

### Export a layer stack as an image

A layer stack doesn't have a file format, but the catalog can draw it. To export an image of a
layer stack or a layered icon, call ``Catalog/exportImage(of:)`` and encode the result with
``CoreGraphics/CGImage/pngData(orientation:)``:

```swift
guard let image = catalog.exportImage(of: stack.key) else { return }

try image.pngData().write(to: folder.appendingPathComponent("\(stack.name).png"))
```

The image measures ``IconRenderer/defaultPixelSize`` on each side. To render a layered icon at a
different size or with custom options, see <doc:WorkingWithLayeredIcons>.

### Export a symbol as a template

``SymbolTemplateExporter`` writes a ``SymbolVariant`` as an SF Symbols template, which you can
open in the SF Symbols app or add to an Xcode project as a custom symbol. Call
``SymbolTemplateExporter/export(_:from:to:)`` to write the template to a file, or
``SymbolTemplateExporter/template(for:in:)`` to get it as SVG text:

```swift
guard let variant = catalog.symbolVariants.first(where: { $0.name == "custom.badge" }) else { return }

let svg = try SymbolTemplateExporter.template(for: variant, in: catalog)

try SymbolTemplateExporter.export(
    variant,
    from: catalog,
    to: folder.appendingPathComponent("custom.badge.svg")
)
```

The template contains the weights and sizes the catalog stores for the symbol. Both methods
throw ``AuthoringError/symbolNotExportable(_:)`` if they can't read any of the symbol's artwork,
and the first also throws ``AuthoringError/failedToWriteFile(_:)`` if it can't write the file. To
bring an edited template back into the catalog, see <doc:WorkingWithSymbols>.

### Export a layered icon as an Icon Composer bundle

``ComposedIconExporter`` rebuilds an Icon Composer `.icon` bundle from the renditions of a layered
icon. Pass the name of the icon's asset to ``ComposedIconExporter/export(named:from:to:)``:

```swift
let bundleURL = folder.appendingPathComponent("AppIcon.icon")

try ComposedIconExporter.export(named: "AppIcon", from: catalog, to: bundleURL)
```

The method throws ``AuthoringError/composedIconNotFound(_:)`` if the catalog has no layered icon
with that name.

A compiled icon doesn't retain everything from its source. The catalog doesn't store hidden
layers, or the position of a group separately from the positions of its layers, so the exported
bundle doesn't include them. To bring an edited bundle back into the catalog, see
<doc:WorkingWithLayeredIcons>.
