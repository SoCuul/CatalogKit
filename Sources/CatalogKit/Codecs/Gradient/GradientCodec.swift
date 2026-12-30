import CCoreUI
import CoreGraphics
import Foundation

enum GradientCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.gradient]


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        guard let gradient = context.raw.gradient() else { return nil }
        return .gradient(RenditionPSDGradient(
            gradient,
            rawStyle: context.raw.gradientStyle(),
            drawingAngle: context.raw.gradientDrawingAngle()
        ))
    }

    // CoreUI builds no rendition for a gradient without stops, but a catalog can store one blanked out
    static func emptyGradient(in record: CSIRecord) -> RenditionContent? {
        var reader = ByteReader(record.payload)
        guard let header = try? reader.read(GradientBlockHeader.self),
              header.tag == GradientBlockHeader.tag,
              header.isEmpty
                else { return nil }

        return .gradient(RenditionPSDGradient(
            rawStyle: header.style,
            drawingAngle: Double(header.drawingAngle),
            rawBlendMode: Int(header.blendMode),
            fillColor: CGColor(colorSpace: .sRGBSpace, components: header.fillColor.map { CGFloat($0) }),
            isDithered: header.isDithered != 0,
            smoothingCoefficient: Double(header.smoothingCoefficient)
        ))
    }

    static func stopLocations(raw: [Double], count: Int) -> [Double] {
        if !raw.isEmpty {
            return raw
        }
        if count > 1 {
            return (0 ..< count).map { Double($0) / Double(count - 1) }
        }
        return count == 1 ? [0] : []
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .gradient(let gradient) = context.content else {
            throw EditError(context.key, .unsupportedContent)
        }
        guard let psdGradient = gradient.psdGradient else {
            throw EditError(context.key, .failedToEncode)
        }

        // A gradient has no bitmap, so the generator only needs the stored canvas
        let generator = CSIGenerator(
            canvasSize: context.raw.unslicedSize(),
            sliceCount: 1,
            layout: Int16(CSILayout.gradient.rawValue)
        )

        generator.gradient = psdGradient
        return try context.encoded(generator)
    }

}


// MARK: - Preview

extension GradientCodec: RenditionCodecPreview {
    static func preview(_ context: PreviewContext) -> CGImage? {
        context.content.gradient(color: context.color)?.previewImage(at: context.size)
    }
}


// MARK: - CoreUI Bridging

extension RenditionPSDGradient {

    init(_ gradient: CUIThemeGradient, rawStyle: UInt32, drawingAngle: Double) {
        self.init(
            rawStyle: rawStyle,
            drawingAngle: drawingAngle,
            rawBlendMode: Int(gradient.blendMode),
            isDithered: gradient.isDithered,
            smoothingCoefficient: gradient.smoothingCoefficient
        )

        // Only the evaluator holds the midpoints
        let evaluator = gradient.value(forKey: "gradientEvaluator") as? CUIPSDGradientEvaluator
        colorMidpointLocations = (evaluator?.colorMidpointLocations() as? [NSNumber])?.map(\.doubleValue) ?? []
        opacityMidpointLocations = (evaluator?.opacityMidpointLocations() as? [NSNumber])?.map(\.doubleValue) ?? []

        // Alpha is the evaluator's `fillCoefficient`, not the gradient's `CUIColor`
        fillColor = gradient.fillColor.cgColor?.copy(alpha: evaluator?.fillCoefficient() ?? 1)

        // `colorStops()` spreads a double stop 0.01 apart, and samples have the opacity ramp in their alpha
        let colors = evaluator?.colorStops().compactMap { $0 as? CUIPSDGradientColorStop } ?? []
        colorStops = colors.flatMap { stop -> [ColorStop] in
            guard let double = stop as? CUIPSDGradientDoubleColorStop else {
                return [ColorStop(color: stop.gradientColor.cgColor, location: stop.location)]
            }
            return [
                ColorStop(color: double.leadInColor.cgColor, location: stop.location),
                ColorStop(color: double.leadOutColor.cgColor, location: stop.location),
            ]
        }

        let opacities = evaluator?.opacityStops().compactMap { $0 as? CUIPSDGradientOpacityStop } ?? []
        opacityStops = opacities.flatMap { stop -> [OpacityStop] in
            guard let double = stop as? CUIPSDGradientDoubleOpacityStop else {
                return [OpacityStop(opacity: stop.opacity, location: stop.location)]
            }
            return [
                OpacityStop(opacity: double.leadInOpacity, location: stop.location),
                OpacityStop(opacity: double.leadOutOpacity, location: stop.location),
            ]
        }

        colorMidpointLocations = Self.splittingDoubles(colorMidpointLocations, doubles: colors.map { $0.isDouble() })
        opacityMidpointLocations = Self.splittingDoubles(opacityMidpointLocations, doubles: opacities.map { $0.isDouble() })
    }

    private static func splittingDoubles(_ midpoints: [Double], doubles: [Bool]) -> [Double] {
        guard !midpoints.isEmpty else { return [] }

        var result: [Double] = []
        for (index, isDouble) in doubles.enumerated() {
            if isDouble {
                result.append(0.5)
            }
            if midpoints.indices.contains(index) {
                result.append(midpoints[index])
            }
        }

        return result
    }

    static func joiningDoubles<Stop>(
        _ stops: [Stop],
        midpoints: [Double],
        location: (Stop) -> Double
    ) -> (stops: [(leadIn: Stop, leadOut: Stop?)], midpoints: [Double]) {
        var joined: [(leadIn: Stop, leadOut: Stop?)] = []
        var innerGaps = Set<Int>()

        var index = 0
        while index < stops.count {
            if index + 1 < stops.count, location(stops[index]) == location(stops[index + 1]) {
                joined.append((stops[index], stops[index + 1]))
                innerGaps.insert(index)
                index += 2
            }
            else {
                joined.append((stops[index], nil))
                index += 1
            }
        }

        let kept = midpoints.indices.filter { !innerGaps.contains($0) }.map { midpoints[$0] }
        return (joined, kept)
    }

    var psdGradient: CUIPSDGradient? {
        let usable = colorStops.filter { $0.color?.psdGradientColor != nil }
        let joinedColors = Self.joiningDoubles(usable, midpoints: colorMidpointLocations, location: \.location)
        let colors = joinedColors.stops.compactMap { leadIn, leadOut -> CUIPSDGradientColorStop? in
            guard let inColor = leadIn.color?.psdGradientColor else { return nil }
            guard let outColor = leadOut?.color?.psdGradientColor else {
                return CUIPSDGradientColorStop(location: leadIn.location, gradientColor: inColor)
            }
            return CUIPSDGradientDoubleColorStop(location: leadIn.location, leadIn: inColor, leadOutColor: outColor)
        }

        // The evaluator raises an exception without one
        guard !colors.isEmpty else { return nil }

        let joinedOpacities = Self.joiningDoubles(opacityStops, midpoints: opacityMidpointLocations, location: \.location)
        let opacities = joinedOpacities.stops.map { leadIn, leadOut -> CUIPSDGradientOpacityStop in
            guard let leadOut else {
                return CUIPSDGradientOpacityStop(location: leadIn.location, opacity: leadIn.opacity)
            }
            return CUIPSDGradientDoubleOpacityStop(
                location: leadIn.location,
                leadInOpacity: leadIn.opacity,
                leadOutOpacity: leadOut.opacity
            )
        }

        let evaluator = CUIPSDGradientEvaluator(
            colorStops: colors,
            colorMidpoints: joinedColors.midpoints.map { NSNumber(value: $0) },
            opacityStops: opacities,
            opacityMidpoints: joinedOpacities.midpoints.map { NSNumber(value: $0) },
            smoothingCoefficient: smoothingCoefficient,
            fill: fillColor?.psdGradientColor ?? _psdGradientColor(),
            dither: isDithered
        )
        evaluator.blendMode = Int32(truncatingIfNeeded: rawBlendMode)

        // No `setFillCoefficient:`, as the initializer already took it from the fill color's alpha
        return CUIPSDGradient(evaluator: evaluator, drawingAngle: drawingAngle, gradientStyle: rawStyle)
    }

}


extension _psdGradientColor {
    var cgColor: CGColor {
        CGColor(colorSpace: .sRGBSpace, components: [red, green, blue, alpha]) ?? CGColor(gray: 0, alpha: 1)
    }
}


extension CGColor {
    var psdGradientColor: _psdGradientColor? {
        guard let components = sRGBComponents else { return nil }
        return _psdGradientColor(
            red: components.red,
            green: components.green,
            blue: components.blue,
            alpha: components.alpha
        )
    }
}
