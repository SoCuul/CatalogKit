# Editing a catalog

Make undoable changes to a catalog, and save them to a file.

@Metadata {
    @PageImage(purpose: card, source: "writingCatalog-card")
}

## Overview

CatalogKit treats every change to a catalog as part of a transaction. You describe the changes you
want in a closure, and the catalog either makes all of them or none of them. The changes apply to
a private copy of the catalog, so the file on disk stays as it was until you save.

### Group changes into a transaction

To edit a catalog, call ``Catalog/edit(_:_:)``. The method passes your closure a ``Transaction``,
and you call the transaction's methods to request each change:

```swift
catalog.undoManager = undoManager

try catalog.edit("Replace Content") { edit in
    edit.setContent(.image(newImage), of: key)
    edit.setAttributes(attributes, of: key)
}

try catalog.save()
```

A transaction can also remove a rendition, insert one from another catalog, and rename an asset.
For the complete set of operations, see ``Transaction``. The following articles cover each kind
of change:

- <doc:AddingAndRemovingRenditions>
- <doc:ReplacingImageContent>
- <doc:EditingColorsAndGradients>
- <doc:WorkingWithSymbols>
- <doc:MergingCatalogs>

The catalog makes all the changes in a transaction as a single step. If you assign an undo manager
to ``Catalog/undoManager``, the catalog registers that step with it, and uses the string you pass
to ``Catalog/edit(_:_:)`` as the name of the undo action.

### Handle edits that fail

When the catalog can't make one of the changes in a transaction, ``Catalog/edit(_:_:)`` throws an
``EditError`` and makes none of them. The error's ``EditError/reason`` explains why the catalog
refused the change, and its ``EditError/key`` identifies the rendition the change was for, if any.

```swift
do {
    try catalog.edit("Delete") { edit in
        edit.remove(key)
    }
}
catch {
    switch error.reason {
        case .renditionNotFound:
            reload()
        case .readOnlyCatalog:
            disableEditing()
        default:
            present(error)
    }
}
```

The method declares the type of error it throws, so the `catch` clause receives an ``EditError``
without a cast.

Some catalogs can't be edited at all. Check ``Catalog/isReadOnly`` before you start an edit.

### Respond to changes

To find out when a catalog changes, assign a closure to ``Catalog/onChange``. The catalog calls it
once after every edit, undo, and redo, and passes a ``Catalog/Changes`` value listing the updated
and removed items.

```swift
catalog.onChange = { changes in
    reload(changes.updated, removing: changes.removed)
}
```

The updated items include any rendition that draws from one you changed, such as a layer stack
whose layer has new content. Refresh the items the catalog reports, and you don't need to work
out the dependencies yourself.

### Save your changes

``Catalog/isDirty`` tells you whether the catalog has unsaved edits. To write them over the file
the catalog was opened from, call ``Catalog/save()``. To save to a different location, which
becomes the catalog's ``Catalog/url``, call ``Catalog/save(to:)``. For a copy that leaves the
catalog's location alone, call ``Catalog/write(to:)``.
