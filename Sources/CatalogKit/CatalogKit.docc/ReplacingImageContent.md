# Replacing a rendition's content

Store new artwork in a rendition, and change the attributes stored with it.

## Overview

A rendition has two parts you can change independently. Its content is the payload that
``Catalog/content(of:)`` decodes, such as the pixels of an image. Its ``Rendition/attributes`` are
settings stored with the payload, such as opacity, template rendering mode, and the slicing that
controls how an image resizes.

A ``Transaction`` has an operation for each part. For more information about transactions, see
<doc:EditingACatalog>.

### Replace an image's pixels

Wrap a `CGImage` in ``RenditionContent/image(_:)`` and pass it to
``Transaction/setContent(_:of:)``:

```swift
guard let source = CGImageSourceCreateWithURL(imageURL as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else { return }

try catalog.edit("Replace Image") { edit in
    edit.setContent(.image(image), of: key)
}
```

The new image can be a different size from the one it replaces. The rendition takes on the size of
the new image, and the catalog scales its slicing and alignment rectangles to fit. The rendition's
key, kind, and attributes stay the same.

You replace an image that's packed into a shared sheet the same way. The catalog draws the new
pixels into the image's place on the sheet, and reports the sheet and the other images on it as
updated when it calls ``Catalog/onChange``.

If the new content is identical to what the catalog already stores, the transaction makes no
change and doesn't register an undo step.

The catalog stores an image at the depth you give it. An image with 16 bits per component is
stored in a 16-bit extended-range record, whatever the record held before, and an 8-bit image in
an 8-bit one. A wide-gamut image keeps its gamut at either depth.

### Replace content with a file

When the new content is a file on disk, call ``Catalog/replacementContent(for:fromFile:)``. The
method reads the file as the rendition's own kind, so you don't need to decode it or pick the
matching ``RenditionContent`` case yourself:

```swift
guard let content = catalog.replacementContent(for: key, fromFile: fileURL) else { return }

try catalog.edit("Replace Content") { edit in
    edit.setContent(content, of: key)
}
```

A bitmap takes any image file, a PDF or SVG rendition and a symbol take a file of their own
format, a Mica archive takes a `.caar` file, and raw data takes any file. The method returns `nil`
when the rendition's kind doesn't accept the file or the file can't be read as that kind. To
check a file by its extension before reading it, such as when you validate a drag, call
``Rendition/Kind-swift.enum/acceptsFile(at:)``.

What a file doesn't hold carries over from the rendition: a symbol keeps its ``GlyphFormat``, and
every rendition keeps its attributes. If you have the file's bytes instead of a URL, call
``Catalog/replacementContent(for:fromFileData:utiType:)``.

Raw data is the one kind whose attributes describe the file itself: its
``Rendition/Attributes-swift.struct/utiType`` names the type of the bytes. When you replace raw
data with a file of another type, call ``Catalog/replacementUTIType(for:fromFileOfType:)`` and
store the identifier it returns in the same transaction:

```swift
guard let rendition = catalog.renditions[key],
      let content = catalog.replacementContent(for: key, fromFile: fileURL)
        else { return }

try catalog.edit("Replace Content") { edit in
    edit.setContent(content, of: key)

    if case .rawData = content,
       let type = UTType(filenameExtension: fileURL.pathExtension),
       let utiType = catalog.replacementUTIType(for: key, fromFileOfType: type)
    {
        var attributes = rendition.attributes
        attributes.utiType = utiType
        edit.setAttributes(attributes, of: key)
    }
}
```

The method returns `nil` when the rendition should keep its identifier: the file has the type the
rendition already exports as, or a type the system doesn't declare.

### Replace other kinds of content

The content you store needs to match the rendition's kind. A PDF rendition accepts
``RenditionContent/pdf(_:)``, an SVG rendition accepts ``RenditionContent/svg(_:)``, and so on.
The following example replaces the vector artwork of an asset, in whichever form each of its
renditions stores it:

```swift
let document = try SVGDocument(fileURL: svgURL)
let pdf = try Data(contentsOf: pdfURL)

try catalog.edit("Replace Content") { edit in
    for rendition in catalog.renditions(named: "Glyph") {
        switch rendition.kind {
            case .svg: edit.setContent(.svg(document), of: rendition.key)
            case .pdf: edit.setContent(.pdf(pdf), of: rendition.key)
            default: break
        }
    }
}
```

If the content doesn't match the rendition's kind, or CatalogKit can read that kind but can't
write it, the transaction fails with ``EditError/Reason-swift.enum/unsupportedContent``. Data that
isn't a valid PDF document fails with ``EditError/Reason-swift.enum/invalidVectorData``.

### Change part of a rendition's content

Some content is a value with properties, such as a packed image and its position on the sheet. To
change one property, decode the content, modify the value, and store it again. The following
example moves a packed image to a different position:

```swift
guard case .packedImage(var member) = try catalog.content(of: key) else { return }

member.frameInTarget.origin = CGPoint(x: 64, y: 0)

try catalog.edit("Position") { edit in
    edit.setContent(.packedImage(member), of: key)
}
```

The transaction fails with ``EditError/Reason-swift.enum/frameOutsideSheet`` if the frame extends
past the edge of the sheet.

### Preview content before you store it

To show what a change looks like before you commit it, call
``Catalog/image(of:at:pointSize:scale:)``. The method draws the content you pass as though the
catalog already stored it under the key:

```swift
let preview = catalog.image(
    of: .svg(document),
    at: key,
    pointSize: CGSize(width: 128, height: 128),
    scale: 2
)
```

### Change a rendition's attributes

Read the rendition's current ``Rendition/attributes``, change the properties you want, and pass
the result to ``Transaction/setAttributes(_:of:)``:

```swift
guard let rendition = catalog.renditions[key] else { return }

var attributes = rendition.attributes
attributes.templateRenderingMode = .template
attributes.isFlippable = true
attributes.opacity = 0.8

try catalog.edit("Change Properties") { edit in
    edit.setAttributes(attributes, of: key)
}
```

> Important: The operation stores every attribute, including the ones you didn't change. If you
> start from a new ``Rendition/Attributes`` value instead of the rendition's current attributes,
> you reset the rest to their defaults.

Some records can't store every attribute. If a record can't hold a value you set, the transaction
fails with ``EditError/Reason-swift.enum/attributesNotStored``.

### Change how an image resizes

An image's slicing is one of its attributes. A ``RenditionSlicing`` value describes the pieces
the image divides into, and its ``RenditionSlicing/insets`` are the margins that keep their
size while the center stretches. To change the margins, call ``RenditionSlicing/applying(_:)`` and
store the result:

```swift
var attributes = rendition.attributes
let slicing = attributes.geometry.slicing

if slicing.family == .ninePart {
    let insets = NSEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
    attributes.geometry.slicing = slicing.applying(insets)
}

try catalog.edit("Change Properties") { edit in
    edit.setAttributes(attributes, of: rendition.key)
}
```
