import CCoreUI
import CoreGraphics
import Foundation

enum NamedColorGradientCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.namedColorGradient]


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        guard #available(macOS 26.0, *) else { return nil }

        let rendition = context.raw
        let colorNames = (rendition.colorNames as? [String]) ?? []
        let rawPositions = rendition.colorStops.map(\.doubleValue)
        let positions = GradientCodec.stopLocations(raw: rawPositions, count: colorNames.count)

        var stops: [RenditionNamedGradient.ColorStop] = []
        for (name, location) in zip(colorNames, positions) {
            stops.append(RenditionNamedGradient.ColorStop(name: name, location: location))
        }

        return .namedColorGradient(RenditionNamedGradient(
            namedGradientType: RenditionNamedGradient.NamedGradientType(rawValue: Int(rendition.gradientType)),
            startPoint: rendition.gradientStartPoint,
            endPoint: rendition.gradientEndPoint,
            colorStops: stops
        ))
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .namedColorGradient(let gradient) = context.content else {
            throw EditError(context.key, .unsupportedContent)
        }

        let colorNames = gradient.colorStops.compactMap(\.name)
        guard colorNames.count == gradient.colorStops.count else {
            throw EditError(context.key, .unsupportedContent)
        }
        guard #available(macOS 26.0, *) else {
            throw EditError(context.key, .requiresNewerMacOS)
        }

        // The geometry accessors only exist on the gradient's own rendition class
        let original = context.record.header.layout == CSILayout.namedGradient.rawValue ? context.raw : nil
        guard let gradientType = gradient.namedGradientType.map({ Int64($0.rawValue) }) ?? original?.gradientType,
              let start = gradient.startPoint ?? original?.gradientStartPoint,
              let end = gradient.endPoint ?? original?.gradientEndPoint
                else { throw EditError(context.key, .unsupportedContent) }

        let generator = CSIGenerator(
            gradientNamed: context.rendition.name,
            type: gradientType,
            start: start,
            end: end,
            colorNames: colorNames,
            colorStops: gradient.colorStops.map { NSNumber(value: $0.location) }
        )

        return try context.encoded(generator)
    }

}


// MARK: - Preview

extension NamedColorGradientCodec: RenditionCodecPreview {

    static func preview(_ context: PreviewContext) -> CGImage? {
        context.content.gradient(color: context.color)?.previewImage(at: context.size)
    }

}
