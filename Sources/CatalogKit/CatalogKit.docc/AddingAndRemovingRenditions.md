# Adding and removing renditions

Insert renditions from another catalog, remove the ones you no longer need, and rename assets.

## Overview

You add a rendition to a catalog by copying it from another catalog. The source can be a file you
open, or one that ``AssetCompiler`` builds from authored sources. Removing a
rendition and renaming an asset work on the catalog directly.

All three are ``Transaction`` operations, so they support undo and reach the file when you save.
For more information about transactions, see <doc:EditingACatalog>.

### Insert a rendition from another catalog

Open the catalog that contains the rendition, then call ``Transaction/insert(_:from:as:)`` with
the rendition's key. The following example copies every rendition of an asset named `Badge`:

```swift
let source = try Catalog(url: sourceURL)

try catalog.edit("Paste") { edit in
    for rendition in source.renditions(named: "Badge") {
        edit.insert(rendition.key, from: source)
    }
}
```

Each copy keeps its key, its asset name, and the names of its appearance and localization. If the
receiving catalog has no asset with that name, the insertion creates one, and the asset appears in
``Catalog/assets``.

If the receiving catalog already uses the key, or assigns the key's identifier to a different
asset, see <doc:MergingCatalogs>.

### Remove a rendition

Pass a rendition's key to ``Transaction/remove(_:)``. To delete an asset, remove all of its
renditions:

```swift
try catalog.edit("Delete") { edit in
    for rendition in catalog.renditions(named: "Badge") {
        edit.remove(rendition.key)
    }
}
```

The asset stays in ``Catalog/assets``, with no renditions, until you save the catalog. If the
catalog has no rendition under a key you remove, the transaction fails with
``EditError/Reason-swift.enum/renditionNotFound``.

### Check for dependents before you remove a rendition

The catalog lets you remove a rendition that other renditions depend on. A layer stack might draw
it as a layer or use it as a fill, a packed image might crop its pixels from it, and a gradient
might name it as the color of a stop. To avoid leaving those renditions with nothing to draw, call
``Catalog/dependents(of:named:)`` first:

```swift
let keys = catalog.renditions(named: "Accent").map(\.key)
let dependents = catalog.dependents(of: keys)

if dependents.isEmpty {
    try catalog.edit("Delete") { edit in
        for key in keys {
            edit.remove(key)
        }
    }
}
else {
    print("Still in use by", Set(dependents.map(\.name)).sorted())
}
```

The method follows each dependency to its end. If a group of a layered icon draws the rendition,
the result includes both the group and the icon. To get only the renditions that refer directly to
a key, call ``Catalog/referrers(of:)``.

Gradient stops and layer fills refer to a color by name instead of by key. The method looks up the
names of renditions that are still in the catalog. If you've already removed them, pass their
names in the second parameter:

```swift
let removed = catalog.renditions(named: "Accent")

try catalog.edit("Delete") { edit in
    for rendition in removed {
        edit.remove(rendition.key)
    }
}

let dangling = catalog.dependents(of: removed.map(\.key), named: ["Accent"])
```

### Rename an asset

Call ``Transaction/renameAsset(_:to:)`` with the asset's current name and its new one:

```swift
try catalog.edit("Rename") { edit in
    edit.renameAsset("Accent", to: "BrandAccent")
}
```

Renaming doesn't change the keys of the asset's renditions. The catalog updates everything that
refers to the asset by name, including gradient stops, layer fills, and the members of a group.
It also renames the assets that hold a layer stack's layers, which are named after the stack.

The transaction fails with ``EditError/Reason-swift.enum/nameNotFound`` if the catalog has no
asset with the current name, and with ``EditError/Reason-swift.enum/nameInUse`` if another asset
already has the new one.

### Update your references after an edit

A ``Rendition`` is a value, so one you read before an edit doesn't reflect the edit. Read it again
when the catalog calls ``Catalog/onChange``. The ``Catalog/Changes`` value passed to the handler
identifies the items to read again and the items to discard:

```swift
catalog.onChange = { [unowned catalog] changes in
    for case .rendition(let key) in changes.updated {
        show(catalog.renditions[key])
    }

    for case .rendition(let key) in changes.removed {
        hide(key)
    }
}
```
