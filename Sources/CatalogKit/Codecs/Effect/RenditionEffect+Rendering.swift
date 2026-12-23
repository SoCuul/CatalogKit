import CCoreUI
import CoreGraphics
import CoreText
import Foundation

extension Array where Element == RenditionEffect {

    /// Renders these effects onto `text`, fitted and centered in a `pointSize` box.
    ///
    /// The text is set in a semibold system font and shrunk until it fits, leaving room for effects that spread past the glyphs.
    ///
    /// ```swift
    /// let image = effects.cgImage(text: "Hello", pointSize: CGSize(width: 64, height: 32), scale: 2)
    /// ```
    ///
    /// - Parameters:
    ///   - text: What to draw.
    ///   - pointSize: The image's size in points.
    ///   - scale: The backing scale factor, pixels per point.
    ///   - effectScale: The scale the effects were authored at, since their sizes and distances are pixels at that scale.
    ///     Eg: 2 for effects read from a 2x rendition.
    ///
    /// - Returns: An image exactly `pointSize * scale` pixels, or nil when `text` is empty, the box is empty, or CoreUI can't build the effects.
    public func cgImage(
        text: String,
        pointSize: CGSize,
        scale: CGFloat,
        effectScale: Double = 1
    ) -> CGImage? {
        cgImage(text: text, pointSize: pointSize, scale: scale, effectScale: effectScale, base: nil)
    }

    /// Renders these effects onto `shape`.
    ///
    /// - Parameters:
    ///   - shape: The silhouette, of which only the alpha channel is read.
    ///   - scale: How many pixels of `shape` make a point.
    ///   - effectScale: The scale the effects were authored at, since their sizes and distances are pixels at that scale.
    ///
    /// - Returns: An image as large as the effects need, so bigger than `shape` when they spread past its edges,
    ///   or nil when CoreUI can't build the effects.
    public func cgImage(shape: CGImage, scale: CGFloat, effectScale: Double = 1) -> CGImage? {
        guard let preset = shapeEffectPreset(effectScale: effectScale) else { return nil }
        return CUIShapeEffectStack(effectPreset: preset)
            .newFlattenedImage(fromShapeCGImage: shape, withScale: Double(scale))
    }

    func cgImage(
        text: String,
        pointSize: CGSize,
        scale: CGFloat,
        effectScale: Double,
        base: CUIShapeEffectPreset?
    ) -> CGImage? {
        let output = CGSize(width: pointSize.width * scale, height: pointSize.height * scale)
        let outputSide = Swift.min(output.width, output.height)
        guard !text.isEmpty, outputSide > 0 else { return nil }

        let preset: CUIShapeEffectPreset
        if let base, base.decodedEffects == self {
            preset = base
        }
        else if let rebuilt = shapeEffectPreset(effectScale: base?.effectScale() ?? effectScale) {
            preset = rebuilt
        }
        else if let base {
            preset = base
        }
        else {
            return nil
        }

        // An effect CoreUI won't rescale has to be drawn on the canvas it was authored for
        let renderScale = contains(where: \.resistsRescaling)
            ? Swift.max(1, preset.effectScale())
            : outputSide / EffectCanvas.minimumSide

        // No `stack.hasEffects` check: it's false for a preset holding only opacity, which renders fine
        let stack = CUIShapeEffectStack(effectPreset: preset)
        let canvas = EffectCanvas(aspect: output)

        guard let mask = canvas.mask(of: text, scale: renderScale),
              let composite = stack.newFlattenedImage(fromShapeCGImage: mask, withScale: Double(renderScale))
        else { return nil }

        // The stack grows its output to fit the effects, off-center and at no fixed size
        return composite.centered(in: output)
    }

}


private struct EffectCanvas {

    static let minimumSide: CGFloat = 32

    static let fontRatio: CGFloat = 0.5625

    static let margin: CGFloat = 5

    let size: CGSize


    // MARK: - Lifecycle

    init(aspect: CGSize) {
        let shorter = Swift.min(aspect.width, aspect.height)
        size = CGSize(
            width: Self.minimumSide * aspect.width / shorter,
            height: Self.minimumSide * aspect.height / shorter
        )
    }


    // MARK: - Drawing

    func mask(of text: String, scale: CGFloat) -> CGImage? {
        let pixels = CGSize(width: (size.width * scale).rounded(), height: (size.height * scale).rounded())
        guard let context = CGContext.bitmap(size: pixels) else { return nil }

        context.setAllowsAntialiasing(true)
        context.setShouldAntialias(true)
        // Glyphs are a mask, so font smoothing would bake a color fringe into the alpha
        context.setShouldSmoothFonts(false)

        let room = CGSize(
            width: (size.width - Self.margin * 2) * scale,
            height: (size.height - Self.margin * 2) * scale
        )
        let fontSize = Self.minimumSide * Self.fontRatio * scale
        var line = Self.line(text, fontSize: fontSize)
        var bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)

        let fit = Swift.min(1, room.width / bounds.width, room.height / bounds.height)
        if fit < 1 {
            line = Self.line(text, fontSize: fontSize * fit)
            bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        }

        context.textPosition = CGPoint(
            x: (pixels.width - bounds.width) / 2 - bounds.minX,
            y: (pixels.height - bounds.height) / 2 - bounds.minY
        )
        // CoreText, not AppKit string drawing, since renders run off the main thread
        CTLineDraw(line, context)

        return context.makeImage()
    }

    private static func line(_ text: String, fontSize: CGFloat) -> CTLine {
        CTLineCreateWithAttributedString(NSAttributedString(
            string: text,
            attributes: [
                .font: semiboldSystemFont(ofSize: fontSize),
                .foregroundColor: CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1),
            ]
        ))
    }

    private static func semiboldSystemFont(ofSize size: CGFloat) -> CTFont {
        let base = CTFontCreateUIFontForLanguage(.system, size, nil)
            ?? CTFontCreateWithName("Helvetica" as CFString, size, nil)

        // Full bold closes up the counters and hides the inner shadows and glows
        let descriptor = CTFontDescriptorCreateCopyWithAttributes(
            CTFontCopyFontDescriptor(base),
            [kCTFontTraitsAttribute: [kCTFontWeightTrait: 0.3]] as CFDictionary
        )
        return CTFontCreateWithFontDescriptor(descriptor, size, nil)
    }

}
