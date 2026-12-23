# Content types

Read the value each kind of rendition decodes to.

## Overview

``Catalog/content(of:)`` decodes a rendition into a ``RenditionContent`` value, an enumeration
with a case for each kind of content. The following sections show how to get from a rendition's
key to each of those values, and what the values contain. In each example, `key` is the
``Rendition/key`` of a rendition of the appropriate kind.

To choose which renditions to decode, check ``Rendition/kind``. It tells you what a rendition
contains without reading its payload.

### Read an image

A bitmap decodes to ``RenditionContent/image(_:)``, which contains a `CGImage`. The slicing that
controls how the image resizes isn't part of the content. Read it from the rendition's
``Rendition/attributes``, as a ``RenditionGeometry`` value:

```swift
guard let rendition = catalog.renditions[key],
      case .image(let image) = try catalog.content(of: key)
        else { return }

print(image.width, image.height)

let slicing = rendition.attributes.geometry.slicing
if slicing.family == .ninePart {
    print(slicing.insets)
}
```

Several cases contain pixels. To get the pixels regardless of the case, read
``RenditionContent/rasterImage``.

An image that shares a sheet with other images decodes to a ``RenditionPackedImage``. It contains
the image, the key of the sheet, and the image's frame on the sheet:

```swift
guard case .packedImage(let member) = try catalog.content(of: key) else { return }

let sheet = catalog.renditions[member.target]
print(sheet?.name ?? "", member.frameInTarget)
```

A multisize image set, which stores the sizes of an icon set, decodes to an array of
``MultisizeImageSetEntry`` values. The set itself doesn't contain pixels. To get the renditions
for an entry, call ``Catalog/multisizeMembers(of:at:)``:

```swift
guard case .multisizeImageSet(let entries) = try catalog.content(of: key) else { return }

for entry in entries {
    let members = catalog.multisizeMembers(of: key, at: entry.index)
    print(entry.size, members.map { $0.key[.scale] })
}
```

A texture decodes to an image you can display, and a ``RenditionTextureInfo`` value describing
the texture:

```swift
guard case .texture(let image, let info) = try catalog.content(of: key) else { return }

print(image.width, image.height)
print(info.pixelFormatDescription, info.mipmapLevelCount, info.isCubeMap)
```

### Read a color or a gradient

A named color decodes to a ``RenditionColor``:

```swift
guard case .color(let color) = try catalog.content(of: key) else { return }

print(color.cgColor.components ?? [], color.systemColorName ?? "No system color")
```

A catalog stores two kinds of gradient. The stops of a ``RenditionNamedGradient`` refer to named
colors in the catalog, and the stops of a ``RenditionPSDGradient`` contain their colors. Match
the case to read the stops of either kind:

```swift
switch try catalog.content(of: key) {
    case .namedColorGradient(let gradient):
        print(gradient.colorStops.map { ($0.name ?? "", $0.location) })
    case .gradient(let gradient):
        print(gradient.colorStops.map(\.location), gradient.drawingAngle)
    default:
        break
}
```

To draw a gradient of either kind, call ``RenditionContent/gradient(color:)``, which returns a
``GradientRenderable`` value. For more information, see <doc:EditingColorsAndGradients>.

### Read vector artwork

SVG artwork and symbol glyphs both decode to an ``SVGDocument``. To get the document from either
case, read ``RenditionContent/svgDocument``:

```swift
guard let document = try catalog.content(of: key).svgDocument else { return }

print(document.canvasSize)

let image = document.cgImage(scale: 2)
let text = document.data.flatMap { String(data: $0, encoding: .utf8) }
```

A symbol glyph also has a ``GlyphFormat``, and its document provides glyph metrics and the
``SymbolLayer`` values for each rendering mode:

```swift
guard case .vectorGlyph(let document, let format) = try catalog.content(of: key) else { return }

print(format, document.glyphMetrics?.referencePointSize ?? 0)

for layer in document.symbolLayers(in: .multicolor) {
    print(layer.name, layer.suffix ?? "", layer.shapes.count)
}
```

A PDF rendition decodes to ``RenditionContent/pdf(_:)``, which contains the document's data. For
more information about symbols, see <doc:WorkingWithSymbols>.

### Read a layer stack

A layer stack decodes to a ``RenditionLayerStack``, with a ``RenditionLayerReference`` for each
layer. A layer refers to its artwork instead of containing it. To find the renditions a
layer draws from, call ``Catalog/targets(of:in:)``:

```swift
guard case .layerStack(let stack) = try catalog.content(of: key) else { return }

print(stack.kind, stack.size)

for layer in stack.layers {
    let targets = catalog.targets(of: layer, in: key)
    let artwork = targets.content.flatMap { catalog.renditions[$0] }

    print(layer.frame, layer.opacity, artwork?.name ?? "", layer.fillName ?? "")
}
```

To draw a stack, see <doc:WorkingWithLayeredIcons>.

### Read effects and text styles

An effect rendition decodes to an array of ``RenditionEffect`` values, in the order the catalog
stores them. Each case has an associated value with the settings of that effect:

```swift
guard case .effect(let effects) = try catalog.content(of: key) else { return }

for effect in effects {
    switch effect {
        case .dropShadow(let shadow): print(shadow.distance, shadow.angle, shadow.opacity)
        case .colorOverlay(let overlay): print(overlay.opacity, overlay.blendMode)
        case .unsupported(let type): print("Unrecognized effect", type)
        default: break
    }
}
```

A text style decodes to a ``RenditionTextStyle``:

```swift
guard case .textStyle(let style) = try catalog.content(of: key) else { return }

print(style.fontName ?? "", style.fontSize, style.minPointSize, style.maxPointSize)
```

### Read models and AR objects

A catalog stores a 3D model as several renditions. The root of the model decodes to a
``RenditionModelAsset`` that refers to its meshes, and each ``RenditionModelMesh`` refers to its
submeshes. The catalog resolves these references when it decodes, so you can traverse the model
from its root:

```swift
guard case .modelAsset(let asset) = try catalog.content(of: key) else { return }

for mesh in asset.meshes {
    print(mesh.target.name, mesh.target.vertexCount)

    for submesh in mesh.target.submeshes {
        print(submesh.target.name, submesh.target.indexCount, submesh.target.material?.name ?? "")
    }
}
```

A scanned AR object decodes to a ``RenditionRecognitionObject``, which contains the data of the
`.arobject` file. The object's position is in the rendition's attributes, as a
``RecognitionObjectTransformation`` value:

```swift
guard let rendition = catalog.renditions[key],
      case .recognitionObject(let object) = try catalog.content(of: key)
        else { return }

print(object.data.count, object.version)

if let transformation = rendition.attributes.recognitionObjectTransformation {
    print(transformation.translation)
}
```

### Read data and Core Animation archives

A data rendition decodes to ``RenditionContent/rawData(_:)``, and a Core Animation archive
decodes to ``RenditionContent/mica(_:)``. To get the bytes of either one, read
``RenditionContent/rawPayload``. For an archive, ``RenditionContent/micaRootLayer`` provides the
layer tree, which you can play with a ``MicaPlayer``:

```swift
let content = try catalog.content(of: key)

if let rootLayer = content.micaRootLayer {
    view.layer?.addSublayer(rootLayer)

    let player = MicaPlayer(rootLayer: rootLayer)
    player.play()
}
else if let data = content.rawPayload {
    print(data.count)
}
```

## Topics

### Images

- ``RenditionPackedImage``
- ``RenditionSlicing``
- ``SlicingMode``
- ``RenditionGeometry``
- ``RenditionMetrics``
- ``MultisizeImageSetEntry``
- ``RenditionTextureInfo``

### Colors and gradients

- ``RenditionColor``
- ``RenditionNamedGradient``
- ``RenditionPSDGradient``
- ``GradientRenderable``
- ``normalizedGradientAngle(_:)``
- ``SerializedCGColor``
- ``CodableCGColor``

### Vectors and symbols

- ``SVGDocument``
- ``GlyphFormat``
- ``SymbolLayer``

### Layer stacks

- ``RenditionLayerStack``
- ``RenditionLayerReference``

### Effects and text styles

- ``RenditionEffect``
- ``RenditionTextStyle``

### Models and AR objects

- ``RenditionModelAsset``
- ``RenditionModelMesh``
- ``RenditionModelSubmesh``
- ``RenditionModelMaterial``
- ``RenditionModelReference``
- ``RenditionRecognitionObject``
- ``RecognitionObjectTransformation``
