# ``CatalogKit``

Read and edit compiled asset catalogs.

@Metadata {
    @PageColor(blue)
    @PageImage(purpose: icon, source: "catalogKit-icon", alt: "A stack of three rounded layers with a pencil on the top one")
}

## Overview

A compiled asset catalog is the `.car` file that Xcode builds from an asset catalog, and that apps
and system frameworks ship with. Use CatalogKit to inspect what a catalog stores, draw its
content, change that content, and save the result.

You open a file as a ``Catalog``, which presents each record as a ``Rendition``, a value that
describes one variant of an asset. A ``RenditionKey`` identifies each rendition by traits such as
scale, appearance, and idiom, and an ``Asset`` collects the renditions that share a name.

You can also edit a catalog with full undo support, accurately render layered app icons, and exchange SF symbols and composer icons within the catalog.

### Featured

@Links(visualStyle: detailedGrid) {
    - <doc:ReadingACatalog>
    - <doc:EditingACatalog>
    - <doc:WorkingWithSymbols>
    - <doc:WorkingWithLayeredIcons>
}

## Topics

### Essentials

- <doc:ReadingACatalog>
- <doc:EditingACatalog>
- ``Catalog``

### Catalog structure

Explore the assets and renditions in a catalog, and the keys that identify them.

- ``Rendition``
- ``RenditionKey``
- ``Asset``
- ``ElementGroup``
- ``SymbolVariant``
- ``CatalogItem``
- ``KeyedList``
- ``NamedIdentifier``

### Rendition content

Decode a rendition's payload into a typed value that you can inspect, draw, and edit.

- ``RenditionContent``
- <doc:ContentTypes>

### Layered icons

Render a layered icon the way the system does, and find the renditions that each of its layers
draws from.

- <doc:WorkingWithLayeredIcons>
- ``IconRenderer``
- ``LayeredIconAppearance``
- ``LayerTargets``

### Editing

Group changes to a catalog into transactions that you can undo.

- <doc:AddingAndRemovingRenditions>
- <doc:ReplacingImageContent>
- <doc:EditingColorsAndGradients>
- <doc:MergingCatalogs>
- ``Transaction``

### Authoring and exporting

Compile authored assets into a catalog, and convert the contents of a catalog back into files.

- <doc:WorkingWithSymbols>
- <doc:ExportingContent>
- ``AssetCompiler``
- ``ComposedIconExporter``
- ``SymbolTemplateExporter``
- ``IconComposition``
- ``imageExtension(for:)``

### Catalog metadata

Determine how a catalog was built, and the platform it was built for.

- ``CatalogHeader``
- ``CatalogMetadata``
- ``DeploymentPlatform``

### Theme catalogs

Access the tables that a theme catalog stores alongside its renditions.

- ``ThemeColor``
- ``ThemeFont``
- ``ThemeFontSize``
- ``CatalogGlobals``
- ``ProKitNames``

### Record format

Examine how a record stores and compresses its payload.

- ``RenditionProperty``
- ``CSILayout``
- ``CSICompression``
- ``CSICompressionIntent``

### Presentation

Produce display names and descriptions for a catalog's contents.

- ``Describable``
- ``AttributeEnum``

### Compatibility

Find out which catalog features the running version of macOS doesn't support.

- ``CoreUICompatibility``

### Errors

Handle the failures that can occur when you open, edit, save, or author a catalog.

- ``CatalogError``
- ``EditError``
- ``AuthoringError``

### Core Animation archives

Play the animations and states of an archived layer tree.

- ``MicaPlayer``
- ``MicaPlayerDelegate``
