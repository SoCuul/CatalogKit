# ``CatalogKit/RenditionContent``

## Topics

### Creating content from data

- ``init(rawPayload:utiType:)``

### Images

- ``image(_:)``
- ``packedImage(_:)``
- ``multisizeImageSet(entries:)``
- ``texture(image:info:)``

### Colors and gradients

- ``color(_:)``
- ``gradient(_:)``
- ``namedColorGradient(_:)``

### Vector artwork

- ``svg(_:)``
- ``pdf(_:)``
- ``vectorGlyph(_:format:)``

### Layer stacks

- ``layerStack(_:)``

### Effects and text styles

- ``effect(_:)``
- ``textStyle(_:)``

### Models and AR objects

- ``modelAsset(_:)``
- ``modelMesh(_:)``
- ``modelSubmesh(_:)``
- ``recognitionObject(_:)``

### Data and Core Animation archives

- ``rawData(_:)``
- ``mica(_:)``

### Links and names

- ``internalLink(_:)``
- ``externalLink(assetPackIdentifier:tags:)``
- ``nameContent(names:)``

### Content that isn't decoded

- ``thinningPlaceholder``
- ``unsupported(reason:)``

### Getting what the content holds

- ``rasterImage``
- ``svgDocument``
- ``rawPayload``
- ``gradient(color:)``
- ``micaRootLayer``
- ``micaArchive``
- ``modelScene``

### Exporting

- ``isExportable``
- ``exportFileExtension``
- ``exportData()``
- ``export(to:)``
- ``ExportError``
