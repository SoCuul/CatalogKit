# ``CatalogKit/RenditionPSDGradient``

## Topics

### Creating a gradient

- ``init(rawStyle:drawingAngle:rawBlendMode:fillColor:isDithered:smoothingCoefficient:colorStops:opacityStops:colorMidpointLocations:opacityMidpointLocations:)``
- ``init(from:)``

### Getting the gradient's type and direction

- ``style-swift.property``
- ``Style-swift.struct``
- ``rawStyle``
- ``drawingAngle``
- ``isRadial``
- ``isAngleSweep``

### Getting the stops

- ``colorStops``
- ``ColorStop``
- ``opacityStops``
- ``OpacityStop``
- ``colorMidpointLocations``
- ``opacityMidpointLocations``
- ``smoothingCoefficient``

### Compositing

- ``blendMode``
- ``rawBlendMode``
- ``fillColor``
- ``fillCoefficient``
- ``isDithered``

### Drawing

- ``resolvedColorStops``
- ``fitted(toAxisLength:)``
