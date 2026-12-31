# ``CatalogKit/Catalog``

## Topics

### Opening a catalog

- ``init(url:progress:)``
- ``LoadProgress``
- ``url``
- ``isReadOnly``

### Finding renditions

- ``renditions``
- ``renditions(named:)``
- ``renditions(of:)``
- ``assets``
- ``elements``
- ``items``
- ``item(_:)``
- ``symbolVariants``

### Reading content

- ``content(of:)``
- ``color(named:appearance:)``
- ``appearance(of:)``
- ``distinguishingValues(of:among:unset:locale:)-(Rendition,_,_,_)``
- ``distinguishingValues(of:among:unset:locale:)-([Rendition],_,_,_)``
- ``filterValue(ofFieldTitled:in:)``
- ``storedRecord(of:)``
- ``storedImageFileType(of:)``

### Drawing

- ``image(of:scale:)``
- ``image(of:pixelSize:)``
- ``image(of:pointSize:scale:)``
- ``image(of:at:pointSize:scale:)``
- ``image(ofPackedMember:)``
- ``naturalSize(of:)``

### Drawing layer stacks and layered icons

- ``compositeImage(of:renderPixelSize:)``
- ``hasCompositeImage(of:)``
- ``flattenedImage(of:)``
- ``radiosityImage(of:)``
- ``bakedImages(of:)``
- ``solidLayerTextures(drawing:)``
- ``targets(of:in:)``
- ``iconAppearance(of:)``
- ``chicletIndex(of:)``
- ``symbolFillImages(for:)``

### Following references

- ``referrers(of:)``
- ``dependents(of:named:)``
- ``linkTarget(of:)``
- ``linkPath(of:)``
- ``multisizeMembers(of:)``
- ``multisizeMembers(of:at:)``
- ``layerStacks(using:)``
- ``cursors(naming:)``

### Editing

- ``edit(_:_:)``
- ``undoManager``
- ``onChange``
- ``Changes``
- ``replacementContent(for:fromFile:)``
- ``replacementContent(for:fromFileData:utiType:)``
- ``replacementUTIType(for:fromFileOfType:)``
- ``replaceComposedIcon(named:with:)``
- ``replaceSymbol(_:with:)``

### Saving

- ``isDirty``
- ``save()``
- ``save(to:)``
- ``write(to:)``

### Exporting

- ``export(_:to:)``
- ``export(_:toDirectory:named:)``
- ``isExportable(_:)``
- ``exportFilename(of:)``
- ``exportFileExtension(of:)``
- ``exportData(of:)``
- ``exportImage(of:)``
- ``pendingExport(of:)``
- ``pendingExports(of:)``
- ``PendingExport``
- ``ExportError``

### Catalog tables

- ``header``
- ``metadata``
- ``origin-swift.property``
- ``Origin-swift.enum``
- ``infoSections(locale:)``
- ``InfoSection``
- ``keyFormat``
- ``globals``
- ``appearances``
- ``localizations``
- ``themeColors``
- ``themeFonts``
- ``themeFontSizes``
- ``proKitNames``
