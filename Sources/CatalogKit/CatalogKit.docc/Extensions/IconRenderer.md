# ``CatalogKit/IconRenderer``

## Topics

### Checking what can render

- ``isAvailable``
- ``canRender(_:in:)``
- ``isUsingSoftwareRenderer``
- ``environmentDescription``

### Rendering an icon

- ``image(for:in:pixelSize:options:)``
- ``preparedIcon(for:in:pixelSize:options:)``
- ``PreparedIcon``
- ``defaultPixelSize``

### Choosing how an icon renders

- ``Options``
- ``Mode``
- ``Style``
- ``Shape``
- ``Light``
- ``LayoutDirection``
- ``DesignGeneration``
- ``systemTintColor``

### Getting the icon's outline

- ``chicletOutline(for:options:)``
- ``defaultCornerRadius``
- ``defaultRelativeIconInset``

### Managing the texture cache

- ``setTextureCacheCapacity(bytes:)``
- ``clearTextureCache()``
