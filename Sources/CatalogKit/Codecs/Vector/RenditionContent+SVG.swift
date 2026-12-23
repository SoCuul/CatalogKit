extension RenditionContent {

    /// The drawing this content holds, whichever of the two vector kinds it is.
    public var svgDocument: SVGDocument? {
        switch self {
            case .svg(let document), .vectorGlyph(let document, _): return document
            default: return nil
        }
    }

}
