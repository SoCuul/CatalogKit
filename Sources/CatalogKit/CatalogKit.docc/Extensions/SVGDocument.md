# ``CatalogKit/SVGDocument``

## Topics

### Creating a document

- ``init(data:)``
- ``init(string:)``
- ``init(fileURL:)``
- ``Error``

### Getting the document's size and data

- ``canvasSize``
- ``data``
- ``originalData``
- ``originalLayout``

### Drawing

- ``cgImage(scale:)``
- ``cgImage(pixelSize:)``
- ``draw(in:)``

### Reading a symbol's artwork

- ``glyphMetrics-swift.property``
- ``GlyphMetrics-swift.struct``
- ``AlignmentRectInsets``
- ``symbolLayers(in:)``
- ``symbolDefaults``
- ``symbolFillImageNames``

### Drawing a symbol

- ``drawMonochromeSymbol(in:)``
- ``drawMulticolorSymbol(in:color:fillImage:)``

### Reading styles

- ``classNames``
- ``styleRules``

### Saving

- ``write(to:)``
