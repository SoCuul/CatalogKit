<p align="center"><img src="Sources/CatalogKit/CatalogKit.docc/Resources/documentation-art/catalogKit-icon@2x.png" width="128" alt="CatalogKit icon"></p>

<h1 align="center">CatalogKit</h1>

<h3 align="center">Read and edit compiled asset catalogs in Swift</h3>

A compiled asset catalog is the `.car` file that Xcode builds from an asset catalog, and that apps and system frameworks ship with. CatalogKit lets you inspect what a catalog stores, draw its content, change it, and save the result. It's the framework [Divano](https://github.com/SoCuul/Divano) is built on.

Has full read/write support for asset/theme catalogs, and read-only support for ProKit catalogs.

Supports macOS 12 (Monterey) to macOS 27 (Golden Gate)

> [!WARNING]
> CatalogKit uses private Apple frameworks such as CoreUI, which means it is not suitable for use on the App Store, and is subject to breakage with macOS updates.

## Installation

In Xcode, choose File > Add Package Dependencies… and enter `https://github.com/SoCuul/CatalogKit`, or add it to your `Package.swift`:

```swift
.package(url: "https://github.com/SoCuul/CatalogKit", from: "1.0.0")
```

## Usage

A catalog is a list of renditions. Each one is a single variant of an asset (eg: the dark, 2x version of an image), identified by its key.

### Reading

```swift
import CatalogKit

let catalog = try Catalog(url: url)

for asset in catalog.assets {
    print(asset.name, asset.kind, asset.renditions.count)
}

let retina = catalog.renditions(named: "Toolbar").filter { $0.key.scale == .two }
```

Pass a rendition's key to decode, draw or export it:

```swift
let content = try catalog.content(of: rendition.key)
let preview = catalog.image(of: rendition.key, scale: 2)

try catalog.export(rendition.key, toDirectory: folder)
```

### Editing

Edits are grouped into transactions, which either apply completely or not at all. Set an `undoManager` and each one becomes a single undo step.

```swift
catalog.undoManager = undoManager

try catalog.edit("Replace Image") { edit in
    edit.setContent(.image(newImage), of: key)
}

try catalog.save(to: newURL)
```

### Layered icons

Icons made with Icon Composer can be rendered the way the system draws them. Needs macOS 26 or later.

```swift
var options = IconRenderer.Options()
options.appearance = .dark
options.shape = .circle

let icon = IconRenderer.image(for: stack.key, in: catalog, pixelSize: 512, options: options)
```

They can also be exported as a `.icon`, edited in Icon Composer, and put back. Symbols work the same way, as SF Symbols templates. Putting either back needs Xcode installed.

```swift
try ComposedIconExporter.export(named: "AppIcon", from: catalog, to: iconURL)

let compiled = try await AssetCompiler.compileComposedIcon(iconURL, as: "AppIcon", matching: catalog.metadata)
try catalog.replaceComposedIcon(named: "AppIcon", with: compiled)
```

## Documentation

The full documentation is included with the package. In Xcode, choose Product > Build Documentation, then open CatalogKit in the documentation window.

A `Catalog` isn't thread-safe, so use each one from a single thread at a time.
