# Working with layered icons

Find the layered icons in a catalog, render them the way the system does, and replace an icon with
one you compile from an Icon Composer bundle.

@Metadata {
    @PageImage(purpose: card, source: "layeredIcons-card")
}

## Overview

An app icon built with Icon Composer compiles to a layered icon. The catalog stores a layer stack
for each appearance, the groups and artwork the layers draw from, and a set of flattened images
at fixed sizes for systems that can't draw the layers.

The catalog doesn't store the glass, lighting, and shadows of a layered icon. The
system creates them when it draws the icon, and ``IconRenderer`` asks the system to do that for
you. Rendering requires macOS 26. On earlier versions, display one of the flattened images.

### Find the layered icons in a catalog

A layered icon is an ``Asset`` with a ``Asset/kind-swift.property`` of
``Asset/Kind-swift.enum/layeredIcon``. Its renditions include one layer stack for each
appearance. To find out which ``LayeredIconAppearance`` a stack is for, call
``Catalog/iconAppearance(of:)``:

```swift
for asset in catalog.assets where asset.kind == .layeredIcon {
    for stack in asset.renditions where stack.kind == .layerStack {
        guard let appearance = catalog.iconAppearance(of: stack.key) else { continue }

        print(asset.name, appearance)
    }
}
```

The method returns `nil` for other kinds of layer stack, such as the image stacks used by tvOS
and visionOS.

### Draw an icon

The simplest way to draw a layer stack of any kind is
``Catalog/compositeImage(of:renderPixelSize:)``:

```swift
let image = catalog.compositeImage(of: stack.key)
let small = catalog.compositeImage(of: stack.key, renderPixelSize: 256)
```

For a layered icon, the method renders with ``IconRenderer`` when the system supports it, and
returns the stored flattened image when it doesn't. For other stacks, it draws the layers. A
rendered icon measures ``IconRenderer/defaultPixelSize`` on each side unless you request a
different size.

To check whether a stack has anything to draw, without drawing it, call
``Catalog/hasCompositeImage(of:)``.

### Customize the rendering

For control over how an icon renders, call ``IconRenderer/image(for:in:pixelSize:options:)`` with
an ``IconRenderer/Options`` value. The default options match what the system draws, so set only
the properties you want to change:

```swift
var options = IconRenderer.Options()
options.appearance = .dark
options.shape = .circle
options.scale = 2

let image = IconRenderer.image(for: stack.key, in: catalog, pixelSize: 512, options: options)
```

Use ``IconRenderer/Options/mode`` to control the icon's colors. For example, to draw the icon in
a single tint, as the system does when the user chooses tinted icons, pass that tint.
``IconRenderer/systemTintColor`` provides the user's chosen tint, if any:

```swift
var options = IconRenderer.Options()

if let tint = IconRenderer.systemTintColor {
    options.mode = .tinted(tint)
}
```

Use ``IconRenderer/Options/style`` to control what the renderer draws around the artwork. For
example, ``IconRenderer/Style/fullBleed`` omits the mask that gives the icon its shape, so the
artwork fills the canvas.

Some options require macOS 27, including ``IconRenderer/Options/layoutDirection``,
``IconRenderer/Options/designGeneration``, and ``IconRenderer/Options/canvasSize``. On macOS 26,
the renderer draws without them and records what it skipped in
``CoreUICompatibility/missingFeatures``.

### Support earlier versions of macOS

You can call ``IconRenderer`` on any supported version of macOS. Before macOS 26,
``IconRenderer/isAvailable`` is `false` and the drawing methods return `nil`.

To choose between rendering an icon and showing a stored image, call
``IconRenderer/canRender(_:in:)``. The method checks that the system can render, and that the key
belongs to a layered icon or one of its groups, without drawing anything. If it returns `false`,
display the image returned by ``Catalog/flattenedImage(of:)``:

```swift
func iconImage(for stack: RenditionKey, in catalog: Catalog) -> CGImage? {
    if IconRenderer.canRender(stack, in: catalog) {
        return IconRenderer.image(for: stack, in: catalog)
    }

    guard let flattened = catalog.flattenedImage(of: stack) else { return nil }

    return catalog.image(of: flattened.key)
}
```

The catalog stores flattened images only at certain sizes and appearances. To get all of them,
call ``Catalog/bakedImages(of:)``.

Options such as appearance, lighting, and shape apply only to a rendered icon. Where rendering
isn't available, show the stored images as they are:

```swift
if #available(macOS 26, *) {
    showRenderingOptions()
}
else {
    showStoredImages(catalog.bakedImages(of: stack.key))
}
```

### Render icons on a background thread

Drawing is the slow part of rendering an icon, and it doesn't need the catalog. Call
``IconRenderer/preparedIcon(for:in:pixelSize:options:)`` on the thread that owns the catalog, then
draw the ``IconRenderer/PreparedIcon`` it returns on any thread:

```swift
guard let icon = IconRenderer.preparedIcon(for: stack.key, in: catalog) else { return }

DispatchQueue.global(qos: .userInitiated).async {
    let image = icon.image()

    DispatchQueue.main.async {
        show(image)
    }
}
```

> Important: A ``Catalog`` isn't thread-safe. Pass the prepared icon to the background queue, and
> don't call ``IconRenderer`` with the catalog from there.

### Draw a single group

The layers of a layered icon refer to its groups, and each group is a layer stack with its own
layers. To draw one group, pass the group's key to
``IconRenderer/image(for:in:pixelSize:options:)``. The following example decodes an icon's stack,
calls ``Catalog/targets(of:in:)`` to find the rendition each layer refers to, and draws the
ones that are groups:

```swift
guard case .layerStack(let content) = try catalog.content(of: stack.key) else { return }

for layer in content.layers {
    let targets = catalog.targets(of: layer, in: stack.key)

    guard let key = targets.content, let rendition = catalog.renditions[key] else { continue }

    if rendition.kind == .layerStack {
        let groupImage = IconRenderer.image(for: key, in: catalog)
        show(groupImage)
    }
}
```

The method returns `nil` for a group that's too small to separate from the rest of the icon.

### Replace an icon

Replacing a layered icon takes three steps. You export the icon as an Icon Composer bundle, edit
the bundle in Icon Composer, and compile the edited bundle back into the catalog.

To export the bundle, call ``ComposedIconExporter/export(named:from:to:)`` with the name of the
icon's asset. For more information about exporting, see <doc:ExportingContent>.

```swift
let bundleURL = folder.appendingPathComponent("AppIcon.icon")

try ComposedIconExporter.export(named: "AppIcon", from: catalog, to: bundleURL)
```

After you edit the bundle, compile it with ``AssetCompiler/compileComposedIcon(_:as:matching:)``.
The method runs Xcode's `actool`, so it's asynchronous and requires Xcode to be installed. Pass
the icon's name and the ``Catalog/metadata`` of its catalog, so that the compiler builds the icon
for the same platform and deployment target. Then pass the compiled catalog to
``Catalog/replaceComposedIcon(named:with:)``, using the same name:

```swift
do {
    let compiled = try await AssetCompiler.compileComposedIcon(
        bundleURL,
        as: "AppIcon",
        matching: catalog.metadata
    )

    try catalog.replaceComposedIcon(named: "AppIcon", with: compiled)
}
catch {
    switch error {
        case .compilerUnavailable: promptToInstallXcode()
        case .compilationFailed(let reasons): present(reasons)
        default: present(error.localizedDescription)
    }
}
```

The replacement is a single undoable step. Each of the icon's renditions is replaced by its
counterpart in the compiled icon, or removed if it has none, and the flattened images keep their
current sizes.

Both methods throw an ``AuthoringError``, and a failed replacement leaves the catalog unchanged:

| Error | Cause |
| --- | --- |
| ``AuthoringError/compilerUnavailable`` | Xcode isn't installed. |
| ``AuthoringError/unknownPlatform`` | The metadata is `nil`, or names a platform that `actool` doesn't build for. |
| ``AuthoringError/compilationFailed(_:)`` | `actool` refused the bundle. The associated string contains the reasons it gave. |
| ``AuthoringError/composedIconSlotMissing(_:)`` | The compiled icon includes a rendition that the current icon has no image for. |
| ``AuthoringError/edit(_:)`` | The catalog refused one of the changes. |
