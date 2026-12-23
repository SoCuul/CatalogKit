import CCoreUI
import CoreGraphics
import Foundation

enum ColorCodec: RenditionCodec {

    static let kinds: [Rendition.Kind] = [.color]


    // MARK: - Decode

    static func decode(_ context: DecodeContext) -> RenditionContent? {
        guard let cgColor = context.raw.cgColor() else { return nil }

        // CoreUI has no getter for the system color, so it comes out of the `COLR` block itself
        let systemColor = context.record.systemColor

        return .color(RenditionColor(cgColor.takeUnretainedValue(), systemColorName: systemColor?.name))
    }


    // MARK: - Encode

    static func encode(_ context: EncodeContext) throws(EditError) -> EncodeResult {
        guard case .color(let color) = context.content else {
            throw EditError(context.key, .unsupportedContent)
        }
        guard let components = color.cgColor.components else {
            throw EditError(context.key, .missingColorComponents)
        }

        let colorSpaceID = UInt64(color.cgColor.colorSpace?.csiColorSpace.rawValue ?? 0)
        let numberComponents = components.map { NSNumber(value: Double($0)) }

        let generator: CSIGenerator
        if let systemColorName = color.systemColorName {
            generator = CSIGenerator(
                colorNamed: nil,
                colorSpaceID: colorSpaceID,
                components: numberComponents,
                linkedToSystemColorWithName: systemColorName
            )
        }
        else {
            generator = CSIGenerator(colorNamed: nil, colorSpaceID: colorSpaceID, components: numberComponents)
        }

        generator.applyCommon(rendition: context.rendition, stored: context.record)

        // `applyCommon` writes a colorSpaceID that reads back as 0 for every color, so restore the derived gamut
        generator.colorSpaceID = Int16(truncatingIfNeeded: colorSpaceID)

        guard let record = generator.record(preserving: context.record, attributes: context.rendition.attributes) else {
            throw EditError(context.key, .failedToEncode)
        }

        return EncodeResult(record: record, key: context.key)
    }

}


// MARK: - Payload

extension ColorCodec: RenditionCodecPayload {

    static func payloadFingerprint(_ content: RenditionContent) -> Data? {
        guard case .color(let color) = content, let components = color.cgColor.components else { return nil }

        var fingerprint = components.withUnsafeBufferPointer { Data(buffer: $0) }
        fingerprint.append(Data((color.systemColorName ?? "").utf8))

        return fingerprint
    }

}


// MARK: - Color Space

private extension CGColorSpace {

    var csiColorSpace: Rendition.PayloadInfo.ColorSpace {
        switch name {
            case CGColorSpace.sRGB: return .sRGB
            case CGColorSpace.displayP3: return .displayP3
            case CGColorSpace.extendedSRGB: return .extendedRangeSRGB
            case CGColorSpace.extendedLinearSRGB: return .extendedRangeLinearSRGB
            case CGColorSpace.extendedGray: return .extendedRangeGray
            case CGColorSpace.genericGrayGamma2_2, CGColorSpace.linearGray: return .grayGamma22
            default: return .unspecified
        }
    }

}
