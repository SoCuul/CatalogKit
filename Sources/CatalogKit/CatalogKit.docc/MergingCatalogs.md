# Merging catalogs

Copy assets from one catalog into another, and resolve conflicts between their keys, names, and
identifiers.

## Overview

Catalogs that were built separately number their contents separately. Each catalog assigns its
own identifiers to its assets, and maintains its own lists of appearances and localizations. When
you copy a rendition between catalogs with ``Transaction/insert(_:from:as:)``, its key needs to
be valid in the receiving catalog.

The receiving catalog checks each copy, and you can file a copy under a different key when its
original key conflicts. For an introduction to inserting renditions, see
<doc:AddingAndRemovingRenditions>.

### Copy an asset between catalogs

An asset consists of the renditions that share its name, so you copy an asset by inserting each
of its renditions. Perform the insertions in one transaction to make the copy a single undo step:

```swift
let source = try Catalog(url: sourceURL)

guard let asset = source.assets["Badge"] else { return }

try catalog.edit("Paste") { edit in
    for rendition in asset.renditions {
        edit.insert(rendition.key, from: source)
    }
}
```

Each copy keeps its key, its asset name, and the names of its appearance and localization. If the
receiving catalog doesn't define an appearance or a localization that a copy uses, the insertion
adds it to ``Catalog/appearances`` or ``Catalog/localizations``.

### Handle the conflicts that stop a merge

Because a transaction makes all of its changes or none of them, one rejected copy stops the whole
merge. ``Catalog/edit(_:_:)`` throws an ``EditError``. The error's ``EditError/key`` is the key
the copy was being filed under, and its ``EditError/reason-swift.property`` is one of the
following:

| Reason | Cause |
| --- | --- |
| ``EditError/Reason-swift.enum/renditionNotFound`` | The source catalog has no rendition under the key you passed. |
| ``EditError/Reason-swift.enum/keyNotStorable`` | The key sets an attribute that the receiving catalog's keys don't store. |
| ``EditError/Reason-swift.enum/nameInUse`` | The receiving catalog has an asset with the same name, under a different identifier. |
| ``EditError/Reason-swift.enum/identifierInUse`` | The receiving catalog has no asset with that name, and the key's identifier belongs to another asset. |
| ``EditError/Reason-swift.enum/appearanceConflict`` | The receiving catalog pairs the copy's appearance name, or its number, with something else. |
| ``EditError/Reason-swift.enum/localizationConflict`` | The receiving catalog pairs the copy's localization name, or its number, with something else. |
| ``EditError/Reason-swift.enum/unsupportedContent`` | The source catalog's ``Catalog/isReadOnly`` is `true`, or the copy is a texture that you asked to file under a new key. |

The following sections show how to find and resolve these conflicts before you merge.

### Avoid replacing existing renditions

The catalog doesn't treat every conflict as an error. If the receiving catalog already has a
rendition under the same key, and that rendition belongs to the asset the copy is named for, the
copy replaces it. The same is true for a rendition that isn't part of a named asset, such as the
artwork a theme catalog files by element and part.

> Warning: The transaction doesn't fail when a copy replaces an existing rendition, so nothing
> tells you it happened. After you save, the replaced rendition is gone.

To keep the existing renditions, check ``Catalog/renditions`` before you insert:

```swift
try catalog.edit("Paste") { edit in
    for rendition in asset.renditions where catalog.renditions[rendition.key] == nil {
        edit.insert(rendition.key, from: source)
    }
}
```

### Check that a key fits

The keys in a catalog store a fixed set of attributes, which ``Catalog/keyFormat`` lists. The
catalog can't store a copy whose key sets any other attribute. To find these keys before you
merge, compare the attributes each key sets with the ones the catalog stores:

```swift
let carried = Set(catalog.keyFormat.attributes)

let unstorable = asset.renditions.filter { rendition in
    rendition.key.pairs.contains { !carried.contains($0.attribute) }
}
```

### Assign identifiers that don't conflict

The ``RenditionKey/Attribute/identifier`` attribute of a key associates a rendition with its
asset. In the receiving catalog, that identifier might already belong to an unrelated asset, or
the asset you're copying might already exist with a different identifier. In either case, file
the copies under an identifier that's valid in the receiving catalog, by passing a new key as the
last argument to ``Transaction/insert(_:from:as:)``.

The following example chooses an identifier for each asset in the source catalog. An asset that
already exists in the receiving catalog uses its identifier there. Any other asset keeps its
identifier, unless another asset has taken it:

```swift
var taken = Set(catalog.renditions.map { $0.key[.identifier] })
taken.formUnion(catalog.assets.map { $0.baseKey[.identifier] })

var moves: [UInt16: UInt16] = [:]

for asset in source.assets where !asset.renditions.isEmpty {
    let identifier = asset.baseKey[.identifier]

    if let existing = catalog.assets[asset.name] {
        moves[identifier] = existing.baseKey[.identifier]
        continue
    }

    var free = identifier
    while taken.contains(free) {
        free = free % UInt16.max + 1
    }

    taken.insert(free)
    moves[identifier] = free
}
```

After you choose the identifiers, insert each rendition under a key that has its new identifier:

```swift
try catalog.edit("Paste") { edit in
    for asset in source.assets {
        for rendition in asset.renditions {
            var key = rendition.key
            key[.identifier] = moves[key[.identifier]] ?? key[.identifier]

            edit.insert(rendition.key, from: source, as: key)
        }
    }
}
```

### Update references to assets with new identifiers

Changing an asset's identifier breaks any reference containing the old one. A rendition's
``Rendition/references`` property lists the keys it refers to. For example, each layer of a
layer stack has a ``RenditionLayerReference/referenceKey`` that includes the identifier of the
layer's asset. After you insert a stack whose layers have new identifiers, store its content
again with updated references.

The closure you pass to ``Catalog/edit(_:_:)`` can't throw, so decode the stacks from the source
catalog before the transaction begins:

```swift
var stacks: [RenditionKey: RenditionLayerStack] = [:]

for rendition in source.renditions(of: .layerStack) {
    guard case .layerStack(var stack) = try source.content(of: rendition.key) else { continue }

    let layers = stack.layers
    for index in layers.indices {
        guard let identifier = layers[index].referenceKey?[.identifier],
              let moved = moves[identifier]
                else { continue }

        stack.layers[index].referenceKey?[.identifier] = moved
    }

    // A stack with nothing to repoint arrives intact with its insertion
    guard stack.layers != layers else { continue }

    var key = rendition.key
    key[.identifier] = moves[key[.identifier]] ?? key[.identifier]
    stacks[key] = stack
}
```

Then store each stack in the same transaction, after the insertions:

```swift
try catalog.edit("Paste") { edit in
    for asset in source.assets {
        for rendition in asset.renditions {
            var key = rendition.key
            key[.identifier] = moves[key[.identifier]] ?? key[.identifier]

            edit.insert(rendition.key, from: source, as: key)
        }
    }

    for (key, stack) in stacks {
        edit.setContent(.layerStack(stack), of: key)
    }
}
```

> Important: The catalog doesn't verify that a reference leads to a rendition. If you insert a
> stack without updating its layers, the catalog stores it without an error, and the stack draws
> the wrong artwork or none.

References by name don't need to change. Gradient stops and layer fills refer to a color by name,
and a copy keeps its name. For these references to work, the receiving catalog needs the named
asset, so copy it together with the renditions that use it.

### Check appearances and localizations before you merge

A key stores a number for its appearance, and each catalog decides which appearance a number
represents. A copy brings the name its number has in the source catalog. The merge fails if
the receiving catalog uses that name for a different number, or that number for a different name.

To find these conflicts before you merge, compare the appearance tables of the two catalogs:

```swift
let conflicts = source.appearances.filter { appearance in
    catalog.appearances.contains { existing in
        existing != appearance
            && (existing.name == appearance.name || existing.identifier == appearance.identifier)
    }
}
```

Use the same comparison for ``Catalog/localizations``. Leave the renditions that use a
conflicting appearance or localization out of the merge.
