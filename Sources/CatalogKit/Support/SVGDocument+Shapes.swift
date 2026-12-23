import CCoreSVG
import CoreGraphics
import Foundation

extension SVGDocument {

    struct Shape {

        struct Piece {
            let outline: CGPath

            let erases: Bool
        }


        // MARK: -

        let outline: CGPath

        // What a layer tree composes the shape from, when it isn't one plain outline
        let pieces: [Piece]

        let transform: CGAffineTransform

        let classes: [String]

        let clipStrokeKeyframes: String?

        // Path booleans arrived in macOS 13, so a composed shape can't be reduced to one outline before it
        var flattenedOutline: CGPath? {
            guard !pieces.isEmpty else { return outline }
            guard #available(macOS 13, *) else { return nil }

            return pieces.reduce(CGMutablePath() as CGPath) { shape, piece in
                piece.erases ? shape.subtracting(piece.outline) : shape.union(piece.outline)
            }
        }

    }

    private typealias ShapePathCreator = @convention(c) (CGSVGNodeRef) -> Unmanaged<CGPath>?

    // Not in every macOS's CoreSVG, so looked up rather than linked
    private static let createShapePath: ShapePathCreator? = dlsym(
        UnsafeMutableRawPointer(bitPattern: -2),  // RTLD_DEFAULT
        "CGSVGShapeNodeCreateCGPath"
    ).map { unsafeBitCast($0, to: ShapePathCreator.self) }

    private static let transformAtom = CGSVGAtomFromString("transform" as CFString)
    private static let classAtom = CGSVGAtomFromString("class" as CFString)
    private static let keyframesAtom = CGSVGAtomFromString("data-clipstroke-keyframes" as CFString)
    private static let attachmentsAtom = CGSVGAtomFromString("data-d" as CFString)
    private static let identifierAtom = CGSVGAtomFromString("id" as CFString)
    private static let centerXAtom = CGSVGAtomFromString("cx" as CFString)
    private static let centerYAtom = CGSVGAtomFromString("cy" as CFString)

    private static let rotateAnchorIdentifier = "ra"
    private static let outlineIdentifier = "s"
    private static let layerTreeIdentifier = "LayerTree"
    private static let shapeGroupPrefix = "shapeGroupLayer-"

    private static let subpathIndicesProperty = "-sfsymbols-indices"
    private static let fillActionProperty = "-sfsymbols-fill-action"

    // One per piece of artwork a layer can claim: a classed path, or a node of the layer tree
    var shapes: [Shape]? {
        guard let doc else { return nil }

        let root = CGSVGDocumentGetRootNode(doc)
        if let tree = CGSVGNodeFindChildWithStringIdentifier(root, Self.layerTreeIdentifier as CFString),
           let outline = CGSVGNodeFindChildWithStringIdentifier(root, Self.outlineIdentifier as CFString)
        {
            return layerTreeShapes(tree, over: outline)
        }

        return pathShapes(under: root)
    }

    private func pathShapes(under node: CGSVGNodeRef) -> [Shape]? {
        guard let createShapePath = Self.createShapePath else { return nil }

        var shapes: [Shape] = []
        Self.walk(node, under: .identity) { node, transform in
            guard CGSVGNodeGetType(node) == .shape,
                  Self.string(Self.identifierAtom, of: node) != Self.rotateAnchorIdentifier,
                  let outline = createShapePath(node)?.takeRetainedValue()
                    else { return }

            shapes.append(Shape(
                outline: outline,
                pieces: [],
                transform: transform,
                classes: Self.classes(of: node),
                clipStrokeKeyframes: Self.string(Self.keyframesAtom, of: node)
            ))
        }

        return shapes
    }

    // A layer tree's nodes hold no artwork: each names subpaths of the one outline by index
    private func layerTreeShapes(_ tree: CGSVGNodeRef, over source: CGSVGNodeRef) -> [Shape]? {
        guard let outlines = pathShapes(under: source), let transform = outlines.first?.transform else { return nil }

        let subpaths = outlines.flatMap { shape -> [CGPath] in
            var toFirst = shape.transform.concatenating(transform.inverted())
            return Self.closedSubpaths(of: shape.outline.copy(using: &toFirst) ?? shape.outline)
        }

        func outline(_ style: [String: String]) -> CGPath {
            let path = CGMutablePath()
            for index in Self.indices(style[Self.subpathIndicesProperty]) where subpaths.indices.contains(index) {
                path.addPath(subpaths[index])
            }

            return path
        }

        var shapes: [Shape] = []
        func visit(_ node: CGSVGNodeRef) {
            let classes = Self.classes(of: node)
            let children = (0 ..< CGSVGNodeGetChildCount(node)).map { CGSVGNodeGetChildAtIndex(node, $0) }
            guard classes.contains(where: { SymbolLayer.Mode(className: $0) != nil }) else { return children.forEach(visit) }

            let groups = children.compactMap { Self.classes(of: $0).first { $0.hasPrefix(Self.shapeGroupPrefix) } }
            let pieces = groups.map { group -> Shape.Piece in
                let style = style(named: group)
                return Shape.Piece(outline: outline(style), erases: style[Self.fillActionProperty] == "erase")
            }
            let ownStyle = classes.lazy.map { self.style(named: $0) }.first { $0[Self.subpathIndicesProperty] != nil }

            shapes.append(Shape(
                outline: outline(ownStyle ?? [:]),
                pieces: pieces,
                transform: transform,
                classes: classes,
                clipStrokeKeyframes: nil
            ))
        }
        visit(tree)

        return shapes
    }

    // The declarations of the `.name { … }` rule, by property. Empty when the document has no such rule.
    func style(named name: String) -> [String: String] {
        guard let doc, let map = CGSVGDocumentGetNamedStyle(doc, "." + name as CFString) else { return [:] }

        var style: [String: String] = [:]
        CGSVGAttributeMapEnumerate(map) { atom, attribute, _ in
            style[CGSVGAtomCopyString(atom) as String] = CGSVGAttributeCopyString(attribute) as String
        }

        return style
    }

    private static func classes(of node: CGSVGNodeRef) -> [String] {
        string(classAtom, of: node)?.split(separator: " ").map(String.init) ?? []
    }

    private static func indices(_ list: String?) -> [Int] {
        list?.split { $0 == " " || $0 == "," }.compactMap { Int($0) } ?? []
    }

    // An index counts closed subpaths only, which is how CoreUI numbers them
    private static func closedSubpaths(of path: CGPath) -> [CGPath] {
        var subpaths: [CGPath] = []
        var current = CGMutablePath()
        path.applyWithBlock { element in
            let points = element.pointee.points
            switch element.pointee.type {
                case .moveToPoint: current.move(to: points[0])
                case .addLineToPoint: current.addLine(to: points[0])
                case .addQuadCurveToPoint: current.addQuadCurve(to: points[1], control: points[0])
                case .addCurveToPoint: current.addCurve(to: points[2], control1: points[0], control2: points[1])
                case .closeSubpath:
                    current.closeSubpath()
                    subpaths.append(current)
                    current = CGMutablePath()
                @unknown default: break
            }
        }

        return subpaths
    }

    var drawAttachments: [Double]? {
        guard let doc else { return nil }

        var attachments: [Double]?
        Self.walk(CGSVGDocumentGetRootNode(doc), under: .identity) { node, _ in
            guard attachments == nil, let data = Self.string(Self.attachmentsAtom, of: node) else { return }

            attachments = data.split(separator: " ").compactMap { Double($0) }
        }

        return attachments
    }

    var rotateAnchor: CGPoint? {
        guard let doc else { return nil }

        var anchor: CGPoint?
        Self.walk(CGSVGDocumentGetRootNode(doc), under: .identity) { node, transform in
            guard anchor == nil,
                  Self.string(Self.identifierAtom, of: node) == Self.rotateAnchorIdentifier,
                  let x = Self.string(Self.centerXAtom, of: node).flatMap(Double.init),
                  let y = Self.string(Self.centerYAtom, of: node).flatMap(Double.init)
                    else { return }

            anchor = CGPoint(x: x, y: y).applying(transform)
        }

        return anchor
    }

    /// Every name in a `class` attribute anywhere in the document.
    public var classNames: Set<String> {
        guard let doc else { return [] }

        var names: Set<String> = []
        Self.walk(CGSVGDocumentGetRootNode(doc), under: .identity) { node, _ in
            for name in Self.string(Self.classAtom, of: node)?.split(separator: " ") ?? [] {
                names.insert(String(name))
            }
        }

        return names
    }

    /// Every `.class { … }` rule in the document's `<style>` element, by class name, as the declarations it lists.
    ///
    /// Nil when it has no style sheet.
    public var styleRules: [String: [String]]? {
        guard let data,
              let xml = try? XMLDocument(data: data),
              let styleSheet = (try? xml.nodes(forXPath: "//*[local-name()='style']"))?.first?.stringValue
                else { return nil }

        var rules: [String: [String]] = [:]
        for block in styleSheet.split(separator: "}") {
            let parts = block.split(separator: "{", maxSplits: 1)
            guard parts.count == 2 else { continue }

            let selector = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
            guard selector.hasPrefix(".") else { continue }

            rules[String(selector.dropFirst())] = parts[1]
                .split(separator: ";")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        }

        return rules
    }

    private static func walk(
        _ node: CGSVGNodeRef,
        under parent: CGAffineTransform,
        _ visit: (CGSVGNodeRef, CGAffineTransform) -> Void
    ) {
        var transform = parent
        var local = CGAffineTransform.identity
        if let attribute = ownAttribute(transformAtom, of: node), CGSVGAttributeGetTransform(attribute, &local) {
            transform = local.concatenating(parent)
        }

        visit(node, transform)
        for index in 0 ..< CGSVGNodeGetChildCount(node) {
            walk(CGSVGNodeGetChildAtIndex(node, index), under: transform, visit)
        }
    }

    // `CGSVGNodeFindAttribute` also returns an ancestor's value, which would apply an inherited transform twice
    private static func ownAttribute(_ atom: CGSVGAtom, of node: CGSVGNodeRef) -> CGSVGAttributeRef? {
        CGSVGAttributeMapGetAttribute(CGSVGNodeGetAttributeMap(node), atom)
    }

    private static func string(_ atom: CGSVGAtom, of node: CGSVGNodeRef) -> String? {
        ownAttribute(atom, of: node).flatMap(CGSVGAttributeCopyString).map { $0 as String }
    }

}


// MARK: - Fidelity

extension SVGDocument {

    func hasSameArtwork(as other: SVGDocument) -> Bool {
        guard let doc,
              let otherDoc = other.doc,
              let shapes,
              let otherShapes = other.shapes,
              shapes.count == otherShapes.count
                else { return false }

        // A decoded glyph has a canvas and no view box of its own, so only the origin compares
        let origin = CGSVGRootNodeGetViewbox(CGSVGDocumentGetRootNode(doc)).origin
        let otherOrigin = CGSVGRootNodeGetViewbox(CGSVGDocumentGetRootNode(otherDoc)).origin
        // A decimal that went through the binary form can come back one ulp off, in the canvas as in an outline
        guard origin == otherOrigin,
              Self.matches(canvasSize.width, other.canvasSize.width),
              Self.matches(canvasSize.height, other.canvasSize.height)
                else { return false }

        // The binary encoder cuts a style value short at a doubled space, so the layers compare as well
        guard symbolDefaults == other.symbolDefaults else { return false }

        return zip(shapes, otherShapes).allSatisfy { shape, otherShape in
            shape.transform == otherShape.transform
                && shape.classes == otherShape.classes
                && shape.classes.allSatisfy { style(named: $0) == other.style(named: $0) }
                && Self.matches(shape.outline, otherShape.outline)
                && shape.pieces.elementsEqual(otherShape.pieces) { piece, otherPiece in
                    piece.erases == otherPiece.erases && Self.matches(piece.outline, otherPiece.outline)
                }
        }
    }

    private static func matches(_ path: CGPath, _ other: CGPath) -> Bool {
        elements(of: path).elementsEqual(elements(of: other), by: matches)
    }

    private static func elements(of path: CGPath) -> [Double] {
        var values: [Double] = []
        path.applyWithBlock { element in
            let count: Int
            switch element.pointee.type {
                case .moveToPoint, .addLineToPoint: count = 1
                case .addQuadCurveToPoint: count = 2
                case .addCurveToPoint: count = 3
                default: count = 0
            }

            values.append(Double(element.pointee.type.rawValue))
            for index in 0 ..< count {
                values.append(element.pointee.points[index].x)
                values.append(element.pointee.points[index].y)
            }
        }

        return values
    }

    private static func matches(_ value: Double, _ other: Double) -> Bool {
        abs(value - other) <= 1e-6 * max(1, abs(value))
    }

}


// MARK: - Symbol Drawing

extension SVGDocument {

    /// Draws a symbol as it renders in monochrome.
    ///
    /// Each layer is filled with the context's fill color at its `monochrome-N` opacity, and a clear-behind layer erases what's under it first.
    /// A symbol's payload may outline its layers with a hairline and leave the fill to its annotations, which ``draw(in:)`` takes literally.
    public func drawMonochromeSymbol(in context: CGContext) {
        drawLayers(in: context, mode: .monochrome, color: { _ in nil }, fillImage: { _ in nil })
    }

    /// Draws a symbol as it renders in multicolor.
    ///
    /// Each layer is filled with the color its `multicolor-N:<color>` class names, as `color` resolves it, or a `custom` layer's own `fill`.
    ///
    /// - Parameters:
    ///   - context: A y-up context, drawn into at the canvas size.
    ///   - color: Takes a name such as `systemBlueColor` or `tintColor`.
    ///     Nil leaves the context's fill color.
    ///   - fillImage: Takes one of ``symbolFillImageNames``, which a layer names in place of a color.
    ///     The image is stretched over the canvas and shows through the layer.
    ///     Nil leaves the layer filled as `color` has it.
    public func drawMulticolorSymbol(
        in context: CGContext,
        color: (String) -> CGColor?,
        fillImage: (String) -> CGImage? = { _ in nil }
    ) {
        drawLayers(in: context, mode: .multicolor, color: color, fillImage: fillImage)
    }

    private func drawLayers(
        in context: CGContext,
        mode: SymbolLayer.Mode,
        color: (String) -> CGColor?,
        fillImage: (String) -> CGImage?
    ) {
        guard let shapes else { return draw(in: context) }

        var layers = symbolLayers(in: mode)
        if layers.isEmpty {
            // A symbol with no annotations is one layer of everything it holds
            layers = [SymbolLayer(name: "", index: 0, suffix: nil, properties: [:], shapes: shapes.map(SymbolLayer.Shape.init))]
        }

        let canvas = CGRect(origin: .zero, size: canvasSize)
        let imageNames = symbolFillImageNames

        context.saveGState()
        context.translateBy(x: 0, y: canvasSize.height)
        context.scaleBy(x: 1, y: -1)
        // Clearing only reaches as far as the layer, never what the context already held
        context.beginTransparencyLayer(auxiliaryInfo: nil)

        for layer in layers {
            // An opaque layer covers what's behind it anyway, and erasing first leaves a seam along its edge
            if layer.clearsBehind, layer.opacity < 1 {
                Self.erasing(in: context) { Self.fill(layer.shapes, in: context) }
            }
            guard layer.opacity > 0 else { continue }

            context.saveGState()
            if let fill = layer.fillColor ?? layer.suffix.flatMap(color) {
                context.setFillColor(fill)
            }
            context.setAlpha(layer.opacity)

            if let image = layer.suffix.flatMap({ imageNames.contains($0) ? fillImage($0) : nil }) {
                context.beginTransparencyLayer(auxiliaryInfo: nil)
                context.setFillColor(gray: 0, alpha: 1)
                Self.fill(layer.shapes, in: context)
                context.setBlendMode(.sourceIn)
                context.translateBy(x: 0, y: canvas.height)
                context.scaleBy(x: 1, y: -1)
                context.draw(image, in: canvas)
                context.endTransparencyLayer()
            }
            else {
                Self.fill(layer.shapes, in: context)
            }
            context.restoreGState()
        }

        context.endTransparencyLayer()
        context.restoreGState()
    }

    private static func fill(_ shapes: [SymbolLayer.Shape], in context: CGContext) {
        // Filled as one path, since one outline is often the hole in another
        let outlines = CGMutablePath()
        for shape in shapes where shape.pieces.isEmpty {
            outlines.addPath(shape.path)
        }
        fill(outlines, in: context)

        for shape in shapes where !shape.pieces.isEmpty {
            // A piece that erases only reaches the pieces before it, never the layers behind
            context.beginTransparencyLayer(auxiliaryInfo: nil)
            for piece in shape.pieces {
                if piece.erases {
                    erasing(in: context) { fill(piece.path, in: context) }
                }
                else {
                    fill(piece.path, in: context)
                }
            }
            context.endTransparencyLayer()
        }
    }

    private static func fill(_ path: CGPath, in context: CGContext) {
        context.addPath(path)
        context.fillPath()
    }

    private static func erasing(in context: CGContext, _ fill: () -> Void) {
        context.saveGState()
        context.setBlendMode(.destinationOut)
        context.setFillColor(gray: 0, alpha: 1)
        fill()
        context.restoreGState()
    }

}


// MARK: - Symbol Layers

extension SVGDocument {

    /// Lists the symbol's layers in one rendering mode, back to front.
    ///
    /// A piece of artwork can belong to several layers, and to none: one no layer claims isn't drawn in that mode.
    ///
    /// - Returns: The layers, or an empty array for a document that isn't annotated for the mode.
    public func symbolLayers(in mode: SymbolLayer.Mode) -> [SymbolLayer] {
        var layers: [SymbolLayer] = []
        for shape in shapes ?? [] {
            for name in shape.classes where SymbolLayer.Mode(className: name) == mode {
                if let index = layers.firstIndex(where: { $0.name == name }) {
                    layers[index].shapes.append(SymbolLayer.Shape(shape))
                }
                else if let layer = SymbolLayer(name: name, style: style(named: name), shape: SymbolLayer.Shape(shape)) {
                    layers.append(layer)
                }
            }
        }

        return layers.sorted { $0.index < $1.index }
    }

    /// The symbol-wide annotations, which are the declarations of the document's `.defaults` rule by property.
    ///
    /// Empty when it has none.
    public var symbolDefaults: [String: String] { style(named: "defaults") }

    /// The names of the images the symbol's multicolor layers are filled with in place of a color.
    ///
    /// Each is the name the image is filed under in the symbol's own catalog.
    /// Empty for nearly every symbol.
    public var symbolFillImageNames: Set<String> {
        let defaults = symbolDefaults
        guard defaults["-sfsymbols-has-fill-images"] == "true" else { return [] }

        return Set(defaults["-sfsymbols-fill-image-names"]?.split(separator: " ").map(String.init) ?? [])
    }

}
