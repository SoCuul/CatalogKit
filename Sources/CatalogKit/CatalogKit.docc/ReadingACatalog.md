# Reading a catalog

Open a compiled asset catalog, find the renditions it stores, and decode or draw their content.

@Metadata {
    @PageImage(purpose: card, source: "readingCatalog-card")
}

## Overview

A compiled asset catalog stores its contents as a flat collection of records, which CatalogKit
calls renditions. Each rendition is one variant of an asset, and a ``RenditionKey`` identifies it
by traits such as scale and appearance. A single asset usually compiles to several renditions. For
example, an image that provides artwork at two scales, for both the light and dark appearances,
produces four renditions that share one name.

### Open a catalog

To read a catalog, create a ``Catalog`` from the URL of a `.car` file. The initializer throws
``CatalogError/unableToOpen(_:)`` if the file isn't a catalog CatalogKit can read.

```swift
let catalog = try Catalog(url: url)
```

Opening a catalog reads the header of each record without decoding any pixels.

> Important: A catalog isn't thread-safe. Use each instance from one thread at a time, and pass
> other threads the values you read from it instead of the catalog itself.

### Find the renditions in a catalog

``Catalog`` organizes its renditions into three collections, each suited to a different way of
browsing the file:

| Property | Contents |
| --- | --- |
| ``Catalog/renditions`` | Every record, in the order the catalog stores them. |
| ``Catalog/assets`` | The catalog's named assets, each with the renditions filed under its name. |
| ``Catalog/elements`` | The renditions that no asset names, grouped by element and then by part. |

Each collection is a ``KeyedList``, which you can iterate in order or subscript by key. To gather
every rendition with a particular name, call ``Catalog/renditions(named:)``. To gather every
rendition of one kind, call ``Catalog/renditions(of:)``.

```swift
for asset in catalog.assets where asset.kind == .imageSet {
    print(asset.name, asset.renditions.count)
}

let appIcon = catalog.assets["AppIcon"]?.renditions ?? []
let pushButtons = catalog.elements[.pushButton]?.renditions ?? []
let colors = catalog.renditions(of: .color)
```

### Filter renditions by scale or appearance

A rendition's ``Rendition/key`` holds the traits that set it apart from the other renditions of
its asset. Subscript the key with a ``RenditionKey/Attribute`` to get the number the catalog
stores, or use a typed property such as ``RenditionKey/scale-swift.property`` to get a named
value:

```swift
let toolbar = catalog.renditions(named: "Toolbar")

let retina = toolbar.filter { $0.key.scale == .two }
let phone = toolbar.filter { $0.key.idiom == .iphone }
```

Appearances work differently, because each catalog numbers its own. Call
``Catalog/appearance(of:)`` to get the ``RenditionKey/Appearance`` that a key's number stands for
in that catalog:

```swift
let dark = catalog.renditions(of: .color).filter { rendition in
    catalog.appearance(of: rendition.key) == .dark
}
```

The catalog lists the appearances and localizations it names in ``Catalog/appearances`` and
``Catalog/localizations``.

### Decode a rendition's content

A ``Rendition`` describes a record, with its ``Rendition/key``, ``Rendition/name``,
``Rendition/kind``, and ``Rendition/attributes``, but it doesn't contain the record's payload. To
get the payload, pass the rendition's key to ``Catalog/content(of:)``. The method decodes the
record into a ``RenditionContent`` value you can switch over:

```swift
switch try catalog.content(of: rendition.key) {
    case .image(let image):             …
    case .color(let color):             …
    case .svg(let document):            …
    case .layerStack(let stack):        …
    case .unsupported(let reason):      …
    default:                            break
}
```

If CatalogKit can't decode a record, the method returns
``RenditionContent/unsupported(reason:)`` instead of throwing. It throws
``CatalogError/noRendition(_:)`` only if the catalog has no record under the key.

The catalog doesn't cache decoded content, so keep the value if you need it more than once. For
information about each case, see <doc:ContentTypes>.

### Draw a rendition

When you only need a picture of a rendition, call ``Catalog/image(of:scale:)`` instead of
decoding its content. The method draws any content that has a single image to show, and returns
`nil` otherwise:

```swift
let preview = catalog.image(of: rendition.key, scale: 2)
```

To draw at an exact size instead of a multiple of the rendition's natural size, call
``Catalog/image(of:pixelSize:)``. To find the size a rendition draws at without drawing it, call
``Catalog/naturalSize(of:)``.

```swift
let thumbnail = catalog.image(of: rendition.key, pixelSize: CGSize(width: 64, height: 64))
```

Layered icons draw through ``IconRenderer``. For more information, see
<doc:WorkingWithLayeredIcons>.

### Follow references between renditions

Renditions often refer to one another. A layer stack refers to its layers, a link refers to the
rendition it stands in for, and a multisize image set refers to the image for each of its sizes.
The catalog resolves these references in both directions:

```swift
catalog.renditions(named: "AppIcon")    // every variant of one asset
catalog.referrers(of: key)              // what points at this rendition
catalog.linkTarget(of: key)             // where a link ends up
catalog.multisizeMembers(of: key)       // the images of a multisize set
catalog.layerStacks(using: key)         // the stacks drawing this rendition
```

### Export a rendition to a file

To save a rendition's content as a file, call ``Catalog/export(_:toDirectory:named:)`` or
``Catalog/export(_:to:)``:

```swift
try catalog.export(key, toDirectory: folder)    // picks the name, and never overwrites
try catalog.export(key, to: fileURL)            // writes exactly there
```

Not every kind of content has a file form. Call ``Catalog/isExportable(_:)`` to check before you
offer an export. For symbol templates, Icon Composer bundles, and the other ways to get content
out of a catalog, see <doc:ExportingContent>.

### Find out how a catalog was built

Every catalog has a ``CatalogHeader``, which records the tool and the framework version that wrote
the file, and how many renditions it holds. Read it from ``Catalog/header``:

```swift
let header = catalog.header

print(header.version)           // the tool that built the catalog
print(header.storageVersion)    // the revision of the catalog's storage format
print(header.renditionCount)

if let timestamp = header.timestamp {
    print(timestamp)
}
```

A catalog can also record the platform it was built for, in ``Catalog/metadata``:

```swift
if let metadata = catalog.metadata, let platform = metadata.platform {
    print(platform, metadata.deploymentPlatformVersion)
}
```

To tell an asset catalog built by Xcode apart from a theme catalog that draws a framework's
controls, check ``Catalog/origin-swift.property``.

### Support earlier versions of macOS

CatalogKit supports macOS 12 and later, and a catalog can store features that need a newer
version than the one that's running. CatalogKit reads what it can instead of failing. To find out
what it skipped, check ``CoreUICompatibility/missingFeatures`` on ``CoreUICompatibility/shared``.
