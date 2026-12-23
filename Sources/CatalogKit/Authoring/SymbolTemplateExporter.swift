import CoreGraphics
import Foundation

/// Writes an SF Symbol out as an SF Symbols template, for SF Symbols or Xcode to take back as a custom symbol.
///
/// Only the cells the catalog holds are written, and SF Symbols interpolates the rest.
public enum SymbolTemplateExporter {

    /// Writes the template for `variant` to `url`, replacing whatever is there.
    ///
    /// - Throws: ``AuthoringError/symbolNotExportable(_:)`` when no cell's artwork can be read,
    ///   and ``AuthoringError/failedToWriteFile(_:)`` when the file can't be written.
    public static func export(
        _ variant: SymbolVariant,
        from catalog: Catalog,
        to url: URL
    ) throws(AuthoringError) {
        let svg = try template(for: variant, in: catalog)

        do {
            try Data(svg.utf8).write(to: url)
        }
        catch {
            throw .failedToWriteFile(url)
        }
    }

    /// Builds the SF Symbols template for `variant`.
    ///
    /// - Parameters:
    ///   - variant: The symbol to export.
    ///   - catalog: The catalog `variant` was found in, which its artwork is read from.
    ///
    /// - Returns: The template as SVG text.
    ///
    /// - Throws: ``AuthoringError/symbolNotExportable(_:)`` when no cell's artwork can be read.
    public static func template(for variant: SymbolVariant, in catalog: Catalog) throws(AuthoringError) -> String {
        var cells: [Cell] = []
        var styleRules: [String: [String]]?
        for rendition in variant.cells {
            guard let document = (try? catalog.content(of: rendition.key))?.svgDocument else { continue }

            styleRules = styleRules ?? document.styleRules
            if let cell = Cell(rendition.key, document) {
                cells.append(cell)
            }
        }
        guard let metrics = cells.first?.metrics else { throw .symbolNotExportable(variant.name) }

        let capHeight = metrics.capLine * Layout.pointSize / metrics.referencePointSize

        var svg = Writer()
        svg.text += """
            <?xml version="1.0" encoding="UTF-8"?>
            <svg version="1.1" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 3300 2200">
             <style>\(Annotations(styleRules: styleRules, cells: cells).css)</style>

            """

        notes(into: &svg, name: variant.name)
        guides(into: &svg, capHeight: capHeight, cells: cells)
        symbols(into: &svg, cells: cells)
        rotateAnchors(into: &svg, cells: cells)
        drawAttachments(into: &svg, cells: cells)
        svg.text += "</svg>\n"

        return svg.text
    }

}


// MARK: - Layout

extension SymbolTemplateExporter {

    fileprivate enum Layout {
        static let pointSize: Double = 100
        static let guideLeft: Double = 263
        static let guideRight: Double = 3036
        static let referenceGlyphX: Double = 339

        static let marginAscent: Double = 95.215
        static let marginDescent: Double = 24.121

        static func column(_ weight: RenditionKey.GlyphWeight) -> Double {
            559.711 + 296.711 * Double(weight.rawValue - 1)
        }

        static func baseline(_ size: RenditionKey.GlyphSize) -> Double {
            696 + 430 * Double(size.rawValue - 1)
        }
    }

    fileprivate static func templateName(_ size: RenditionKey.GlyphSize) -> String {
        switch size {
            case .small: return "S"
            case .medium: return "M"
            case .large: return "L"
        }
    }

}


// MARK: - Cell

extension SymbolTemplateExporter {

    fileprivate struct Cell {

        struct Path {
            let data: String
            let classes: [String]
            let clipStrokeKeyframes: String?
        }


        // MARK: -

        let weight: RenditionKey.GlyphWeight
        let size: RenditionKey.GlyphSize
        let metrics: SVGDocument.GlyphMetrics
        let leftMargin: Double
        let rightMargin: Double
        let paths: [Path]

        let rotateAnchor: CGPoint?

        let drawAttachments: [Double]?

        var id: String { "\(weight.description)-\(templateName(size))" }
        var baseline: Double { Layout.baseline(size) }


        // MARK: - Lifecycle

        init?(_ key: RenditionKey, _ document: SVGDocument) {
            guard let weight = key.glyphWeight,
                  let size = key.glyphSize,
                  let metrics = document.glyphMetrics,
                  metrics.referencePointSize > 0,
                  let shapes = document.shapes,
                  !shapes.isEmpty
                    else { return nil }

            // A template has no layer tree, so each of its layers has to arrive as one outline
            let outlines = shapes.compactMap(\.flattenedOutline)
            guard outlines.count == shapes.count else { return nil }

            let canvas = document.canvasSize
            let insets = metrics.alignmentRectInsets
            let origin = CGPoint(x: -insets.left, y: canvas.height - metrics.baseline)
            let width = Self.templateUnits(canvas.width + insets.left + insets.right, metrics)

            self.weight = weight
            self.size = size
            self.metrics = metrics
            leftMargin = Layout.column(weight) - width / 2
            rightMargin = leftMargin + width

            paths = zip(shapes, outlines).map { shape, outline in
                Path(
                    data: Self.pathData(Self.placing(outline, under: shape.transform, from: origin, metrics)),
                    classes: shape.classes.filter { $0 != Annotations.wireframeClass },
                    clipStrokeKeyframes: shape.clipStrokeKeyframes
                )
            }

            let cellOrigin = CGPoint(x: leftMargin, y: Layout.baseline(size))
            let onArtboard = { (point: CGPoint) in
                CGPoint(
                    x: cellOrigin.x + Self.templateUnits(point.x - origin.x, metrics),
                    y: cellOrigin.y + Self.templateUnits(point.y - origin.y, metrics)
                )
            }

            rotateAnchor = document.rotateAnchor.map(onArtboard)
            drawAttachments = document.drawAttachments.map { data in
                var placed = Array(data.prefix(1))
                for start in stride(from: 1, to: data.count - 3, by: 4) {
                    let point = onArtboard(CGPoint(x: data[start + 2], y: data[start + 3]))
                    placed += [data[start], data[start + 1], point.x, point.y]
                }

                return placed
            }
        }

        // `* 100 / size`, not a precomputed factor, so the decimals match what SF Symbols writes
        private static func templateUnits(_ points: Double, _ metrics: SVGDocument.GlyphMetrics) -> Double {
            points * Layout.pointSize / metrics.referencePointSize
        }

        private static func unitsPerEm(_ scale: Double, _ metrics: SVGDocument.GlyphMetrics) -> Double? {
            let unitsPerEm = metrics.referencePointSize / scale
            let whole = unitsPerEm.rounded()

            return whole != 0 && abs(unitsPerEm - whole) < 0.01 ? whole : nil
        }

        private static func placing(
            _ outline: CGPath,
            under transform: CGAffineTransform,
            from origin: CGPoint,
            _ metrics: SVGDocument.GlyphMetrics
        ) -> CGPath {
            // Insets are 32-bit floats and the transform isn't, so an origin on the margin reads a hair off
            func offset(_ points: Double) -> Double {
                let units = templateUnits(points, metrics)
                return abs(units) < 0.001 ? 0 : units
            }

            func scale(_ factor: Double) -> Double {
                unitsPerEm(factor, metrics).map { Layout.pointSize / $0 } ?? templateUnits(factor, metrics)
            }

            var toCell = CGAffineTransform(
                a: scale(transform.a),
                b: templateUnits(transform.b, metrics),
                c: templateUnits(transform.c, metrics),
                d: scale(transform.d),
                tx: offset(transform.tx - origin.x),
                ty: offset(transform.ty - origin.y)
            )

            return outline.copy(using: &toCell) ?? outline
        }

        private static func pathData(_ path: CGPath) -> String {
            var data = ""
            path.applyWithBlock { pointer in
                let element = pointer.pointee
                let points = { (count: Int) -> [Double] in
                    (0 ..< count).flatMap { [element.points[$0].x, element.points[$0].y] }
                }

                switch element.type {
                    case .moveToPoint: data += "M" + numbers(points(1))
                    case .addLineToPoint: data += "L" + numbers(points(1))
                    case .addQuadCurveToPoint: data += "Q" + numbers(points(2))
                    case .addCurveToPoint: data += "C" + numbers(points(3))
                    case .closeSubpath: data += "Z"
                    @unknown default: break
                }
            }

            return data
        }

        private static func numbers(_ values: [Double]) -> String {
            values.map(number).reduce("") { list, value in
                list.isEmpty || value.hasPrefix("-") ? list + value : list + " " + value
            }
        }

    }

}


// MARK: - Sections

extension SymbolTemplateExporter {

    private static let textStyle = "font-family:sans-serif;font-size:13"
    private static let ruleStyle = "stroke:black;stroke-width:0.5"
    private static let guideStyle = "stroke:#27AAE1;stroke-width:0.5"
    private static let marginStyle = "stroke:#00AEEF;stroke-width:0.5"

    private static let referenceA = """
        M0.993654 0L3.63775 0L29.3281-67.1323L30.0303-67.1323L30.0303-70.459L28.1226-70.459ZM11.6885\
        -24.4799L46.9815-24.4799L46.2315-26.7285L12.4385-26.7285ZM55.1196 0L57.7637 0L30.6382-70.459\
        L29.4326-70.459L29.4326-67.1323Z
        """

    private static func notes(into svg: inout Writer, name: String) {
        svg.open("g", ["id": "Notes"], depth: 1)

        svg.leaf("rect", [
            "height": "2200",
            "id": "artboard",
            "style": "fill:white;opacity:1",
            "width": "3300",
            "x": "0",
            "y": "0",
        ], depth: 2)
        svg.line(style: ruleStyle, x1: Layout.guideLeft, x2: Layout.guideRight, y1: 292, y2: 292)
        svg.text("Weight/Scale Variations", style: textStyle + ";font-weight:bold", x: Layout.guideLeft, y: 322)
        for weight in RenditionKey.GlyphWeight.allCases {
            svg.text(weight.description, style: textStyle + ";text-anchor:middle", x: Layout.column(weight), y: 322)
        }
        for size in RenditionKey.GlyphSize.allCases {
            svg.text(size.description, style: textStyle, x: Layout.guideLeft, y: Layout.baseline(size) + 30)
        }

        svg.line(style: ruleStyle, x1: Layout.guideLeft, x2: Layout.guideRight, y1: 1903, y2: 1903)
        // SF Symbols writes its own template version whatever the symbol was authored against
        let trailing = textStyle + ";text-anchor:end"
        svg.text("Template v.7.0", id: "template-version", style: trailing, x: Layout.guideRight, y: 1933)
        svg.text("Requires Xcode 26 or greater", style: trailing, x: Layout.guideRight, y: 1951)
        svg.text("Generated from \(name)", id: "descriptive-name", style: trailing, x: Layout.guideRight, y: 1969)
        svg.text("Typeset at 100.0 points", style: trailing, x: Layout.guideRight, y: 1987)
        svg.close("g", depth: 1)
    }

    private static func guides(into svg: inout Writer, capHeight: Double, cells: [Cell]) {
        svg.open("g", ["id": "Guides"], depth: 1)

        for size in RenditionKey.GlyphSize.allCases {
            let baseline = Layout.baseline(size)
            svg.open("g", [
                "id": "H-reference",
                "style": "fill:#27AAE1",
                "transform": "matrix(1 0 0 1 \(number(Layout.referenceGlyphX)) \(number(baseline)))",
            ], depth: 2)
            svg.leaf("path", ["d": referenceA], depth: 3)
            svg.close("g", depth: 2)

            let name = templateName(size)
            svg.line(id: "Baseline-\(name)", style: guideStyle, x1: Layout.guideLeft, x2: Layout.guideRight, y1: baseline, y2: baseline)
            svg.line(id: "Capline-\(name)", style: guideStyle, x1: Layout.guideLeft, x2: Layout.guideRight,
                     y1: baseline - capHeight, y2: baseline - capHeight)
        }

        for cell in cells {
            let top = cell.baseline - Layout.marginAscent
            let bottom = cell.baseline + Layout.marginDescent
            svg.line(id: "left-margin-\(cell.id)", style: marginStyle, x1: cell.leftMargin, x2: cell.leftMargin, y1: top, y2: bottom)
            svg.line(id: "right-margin-\(cell.id)", style: marginStyle, x1: cell.rightMargin, x2: cell.rightMargin, y1: top, y2: bottom)
        }
        svg.close("g", depth: 1)
    }

    private static func symbols(into svg: inout Writer, cells: [Cell]) {
        svg.open("g", ["id": "Symbols"], depth: 1)

        for cell in cells {
            svg.open("g", [
                "id": cell.id,
                "transform": "matrix(1 0 0 1 \(number(cell.leftMargin)) \(number(cell.baseline)))",
            ], depth: 2)

            for path in cell.paths {
                var attributes = ["d": path.data]
                attributes["class"] = path.classes.isEmpty ? nil : path.classes.joined(separator: " ")
                attributes["data-clipstroke-keyframes"] = path.clipStrokeKeyframes
                svg.leaf("path", attributes, depth: 3)
            }
            svg.close("g", depth: 2)
        }
        svg.close("g", depth: 1)
    }

    private static func rotateAnchors(into svg: inout Writer, cells: [Cell]) {
        let anchored = cells.compactMap { cell in cell.rotateAnchor.map { (id: cell.id, point: $0) } }
        guard !anchored.isEmpty else { return }

        svg.open("g", ["id": "Anchors"], depth: 1)
        for (id, point) in anchored {
            svg.leaf("circle", [
                "cx": number(point.x),
                "cy": number(point.y),
                "id": "\(id)-rotate-anchor",
                "r": "1",
                "style": "fill:#FFCC00; opacity:1.0;",
            ], depth: 2)
        }
        svg.close("g", depth: 1)
    }

    private static func drawAttachments(into svg: inout Writer, cells: [Cell]) {
        let attached = cells.filter { $0.drawAttachments != nil }
        guard !attached.isEmpty else { return }

        svg.open("g", ["id": "Data"], depth: 1)
        for cell in attached {
            svg.leaf("g", [
                "data-d": (cell.drawAttachments ?? []).map(number).joined(separator: " "),
                "id": "\(cell.id)-draw-attachment-data",
            ], depth: 2)
        }
        svg.close("g", depth: 1)
    }

    fileprivate static func number(_ value: Double) -> String {
        let text = String(format: "%g", value)
        return text == "-0" ? "0" : text
    }

}


// MARK: - Annotations

extension SymbolTemplateExporter {

    fileprivate struct Annotations {

        static let wireframeClass = "SFSymbolsPreviewWireframe"

        private static let modes = ["monochrome", "multicolor", "hierarchical"]

        // These pick subpaths by index, which stops making sense once each layer is written as one path
        private static let layerTreeRulePrefix = "shapeGroupLayer-"
        private static let layerTreeProperties = ["-sfsymbols-indices", "-sfsymbols-clipstroke-indices"]


        // MARK: -

        let css: String


        // MARK: - Lifecycle

        init(styleRules: [String: [String]]?, cells: [Cell]) {
            var rules = (styleRules ?? [:])
                .filter { !$0.key.hasPrefix(Self.layerTreeRulePrefix) }
                .mapValues { declarations in
                    declarations.filter { declaration in
                        !Self.layerTreeProperties.contains { declaration.hasPrefix($0 + ":") }
                    }
                }
            rules[Self.wireframeClass] = nil

            for name in Set(cells.flatMap { $0.paths.flatMap(\.classes) }) where rules[name] == nil {
                if Self.modes.contains(where: { name.hasPrefix($0 + "-") }) {
                    rules[name] = []
                }
            }

            // SF Symbols imports the template without layers unless each mode's rules are a block of their own
            let sorted = rules.sorted { $0.key.localizedStandardCompare($1.key) == .orderedAscending }
            let groups = Dictionary(grouping: sorted) { rule in
                Self.modes.firstIndex { rule.key.hasPrefix($0 + "-") } ?? -1
            }

            css = groups.keys.sorted()
                .map { mode in groups[mode, default: []].map { ".\($0.key) {\($0.value.joined(separator: ";"))}\n" }.joined() }
                .joined(separator: "\n")
        }

    }

}


// MARK: - Writer

extension SymbolTemplateExporter {

    fileprivate struct Writer {

        var text = ""

        mutating func open(_ name: String, _ attributes: [String: String], depth: Int) {
            text += indent(depth) + "<\(name)\(Self.attributes(attributes))>\n"
        }

        mutating func close(_ name: String, depth: Int) {
            text += indent(depth) + "</\(name)>\n"
        }

        mutating func leaf(_ name: String, _ attributes: [String: String], depth: Int) {
            text += indent(depth) + "<\(name)\(Self.attributes(attributes))/>\n"
        }

        mutating func line(id: String? = nil, style: String, x1: Double, x2: Double, y1: Double, y2: Double) {
            var attributes = [
                "style": style,
                "x1": number(x1),
                "x2": number(x2),
                "y1": number(y1),
                "y2": number(y2),
            ]
            attributes["id"] = id
            leaf("line", attributes, depth: 2)
        }

        mutating func text(_ body: String, id: String? = nil, style: String, x: Double, y: Double) {
            var attributes = ["style": style, "transform": "matrix(1 0 0 1 \(number(x)) \(number(y)))"]
            attributes["id"] = id
            text += indent(2) + "<text\(Self.attributes(attributes))>\(Self.escaped(body))</text>\n"
        }

        private func indent(_ depth: Int) -> String {
            String(repeating: " ", count: depth)
        }

        private static func attributes(_ attributes: [String: String]) -> String {
            attributes.sorted { $0.key < $1.key }.map { " \($0.key)=\"\(escaped($0.value))\"" }.joined()
        }

        private static func escaped(_ text: String) -> String {
            text.replacingOccurrences(of: "&", with: "&amp;")
                .replacingOccurrences(of: "<", with: "&lt;")
                .replacingOccurrences(of: ">", with: "&gt;")
                .replacingOccurrences(of: "\"", with: "&quot;")
        }

    }

}
