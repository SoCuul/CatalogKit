# ``CatalogKit/CatalogHeader``

## Topics

### Creating a header

- ``init(isProKit:isBigEndian:frameworkVersion:storageVersion:timestamp:renditionCount:mainVersion:version:uuid:associatedChecksum:schemaVersion:colorSpaceID:keySemantics:)``

### Identifying the tool and framework

- ``version``
- ``mainVersion``
- ``frameworkVersion``
- ``storageVersion``
- ``schemaVersion``

### Identifying the catalog

- ``renditionCount``
- ``timestamp``
- ``uuid``
- ``associatedChecksum``

### Getting the color space

- ``colorSpace-swift.property``
- ``ColorSpace-swift.enum``
- ``colorSpaceID``

### Getting the layout of the keys

- ``keySemantics-swift.property``
- ``KeySemantics-swift.enum``

### Reading a ProKit header

- ``isProKit``
- ``isBigEndian``
- ``validLook``
