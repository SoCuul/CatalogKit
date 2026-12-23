# Editing colors and gradients

Change the colors and gradients in a catalog, including the color table of a theme catalog.

## Overview

A catalog stores color in three ways. A named color, which Xcode compiles from a color set, is a
rendition that decodes to a ``RenditionColor``. A gradient is also a rendition, and its stops
either refer to named colors in the same catalog or contain their colors. A theme catalog, which
holds the artwork a framework draws its controls with, has an additional table of ``ThemeColor``
values that aren't renditions.

You change all three in a ``Transaction``. For more information about transactions, see
<doc:EditingACatalog>.

### Read a named color

A named color has a rendition for each appearance and display gamut it defines. To get the
color for an appearance without finding its rendition, call ``Catalog/color(named:appearance:)``.
The second parameter takes the number a key stores for its
``RenditionKey/Attribute/appearance`` attribute. If the color has no variant for that appearance,
you get the first one it defines:

```swift
let accent = catalog.color(named: "Accent")

for rendition in catalog.renditions(named: "Accent") where rendition.kind == .color {
    let variant = catalog.color(named: "Accent", appearance: rendition.key[.appearance])
    print(catalog.appearance(of: rendition.key) ?? .any, variant?.components ?? [])
}
```

### Change a named color

Decode the rendition's ``RenditionColor``, replace its color, and store the result with
``Transaction/setContent(_:of:)``:

```swift
guard case .color(let color) = try catalog.content(of: key) else { return }

let teal = CGColor(srgbRed: 0.19, green: 0.69, blue: 0.78, alpha: 1)

try catalog.edit("Change Color") { edit in
    edit.setContent(.color(color.replacingColor(teal)), of: key)
}
```

The transaction fails with ``EditError/Reason-swift.enum/missingColorComponents`` if the new color
has no components, which is the case for a pattern color.

### Link a color to a system color

A named color can refer to a system color, such as `systemBlueColor`. When
``RenditionColor/systemColorName`` has a value, the system draws that color and uses the stored
color only as a fallback. Because ``RenditionColor/replacingColor(_:)`` preserves the name, the
previous example doesn't change what the system draws for such a color.

To set the name, create a new value that includes it:

```swift
guard case .color(let color) = try catalog.content(of: key) else { return }

let tied = RenditionColor(color.cgColor, systemColorName: "systemBlueColor")

try catalog.edit("Change Color") { edit in
    edit.setContent(.color(tied), of: key)
}
```

To clear the name, create the value without one, as in `RenditionColor(color.cgColor)`.

### Change a gradient

A catalog stores two kinds of gradient. The stops of a ``RenditionNamedGradient`` refer to named
colors in the same catalog, and the stops of a ``RenditionPSDGradient`` contain their colors. You
change both kinds the same way, by decoding the gradient, modifying it, and storing it again.

The following example sets the type and the stops of a named gradient:

```swift
guard case .namedColorGradient(var gradient) = try catalog.content(of: key) else { return }

gradient.namedGradientType = .linear
gradient.colorStops = [
    RenditionNamedGradient.ColorStop(name: "Sunrise", location: 0),
    RenditionNamedGradient.ColorStop(name: "Dusk", location: 1),
]

try catalog.edit("Change Gradient") { edit in
    edit.setContent(.namedColorGradient(gradient), of: key)
}
```

Each stop needs a name, and a stop without one causes the transaction to fail with
``EditError/Reason-swift.enum/unsupportedContent``. Because a stop refers to its color by name,
changing that color changes every gradient that uses it. The catalog reports those gradients as
updated when it calls ``Catalog/onChange``.

> Important: Storing a named gradient requires macOS 26. On earlier versions, the transaction
> fails with ``EditError/Reason-swift.enum/requiresNewerMacOS``.

Check availability before you start the edit:

```swift
if #available(macOS 26, *) {
    enableGradientEditing()
}
```

A ``RenditionPSDGradient`` also has a set of opacity stops, and the angle of a linear ramp. The
following example changes the angle and the color of the last stop:

```swift
guard case .gradient(var gradient) = try catalog.content(of: key) else { return }

gradient.drawingAngle = 90

if let last = gradient.colorStops.indices.last {
    gradient.colorStops[last].color = CGColor(srgbRed: 1, green: 0.58, blue: 0, alpha: 1)
}

try catalog.edit("Change Gradient") { edit in
    edit.setContent(.gradient(gradient), of: key)
}
```

### Draw a gradient

To draw a gradient of either kind, call ``RenditionContent/gradient(color:)``, which returns a
``GradientRenderable`` value. The closure you pass provides the color for a name, which a named
gradient needs to resolve its stops:

```swift
let content = try catalog.content(of: key)

let gradient = content.gradient { name in
    catalog.color(named: name, appearance: key[.appearance])
}
let image = gradient?.cgImage(pixelSize: CGSize(width: 256, height: 64))
```

### Change a theme color

A theme catalog lists its colors in ``Catalog/themeColors``. A ``ThemeColor`` has a name, and
red, green, blue, and alpha values from 0 to 255. To add a color, or to replace the one with
the same name, call ``Transaction/setThemeColor(_:)``:

```swift
let highlight = ThemeColor(
    id: ThemeColor.ID(name: "selectedControlColor"),
    red: 0,
    green: 122,
    blue: 255,
    alpha: 255
)

try catalog.edit("Change Color") { edit in
    edit.setThemeColor(highlight)
}
```

To change part of an existing color, read it from the table, modify it, and set it again:

```swift
guard var color = catalog.themeColors["selectedControlColor"] else { return }

color.alpha = 128

try catalog.edit("Change Color") { edit in
    edit.setThemeColor(color)
}
```

To remove a color, pass its ``ThemeColor/id-swift.property`` to
``Transaction/removeThemeColor(_:)``:

```swift
try catalog.edit("Delete") { edit in
    edit.removeThemeColor(ThemeColor.ID(name: "selectedControlColor"))
}
```

The transaction fails with ``EditError/Reason-swift.enum/nameNotFound`` if the table has no color
with that identifier.

The catalog reports changes to the table through ``Catalog/onChange``, where each color appears
as a ``CatalogItem/ID-swift.enum/themeColor(_:)`` item.
