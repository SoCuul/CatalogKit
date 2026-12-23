import Foundation

enum CSIInfoChunk: BinaryLayout, Equatable, Sendable {

    case slices(SlicesChunk)
    case metrics(MetricsChunk)
    case compositing(CompositingChunk)
    case uti(UTIChunk)
    case orientation(OrientationChunk)
    case bytesPerRow(BytesPerRowChunk)
    case internalLink(InternalLinkBlock)
    case alphaCroppedFrame(AlphaCroppedFrameChunk)
    case layerReferences(LayerReferencesChunk)
    case nameContent(NameContentChunk)
    case physicalSize(PhysicalSizeChunk)
    case property(PropertyChunk)
    case recognitionObject(RecognitionObjectChunk)
    case glyphMetrics(GlyphMetricsChunk)

    case glyphLayerInfo(GlyphLayerInfoChunk, declaredLength: UInt32)
    case layerLighting(LayerLightingChunk)
    case layerSpecular(LayerSpecularChunk)
    case layerRefraction(LayerRefractionChunk)
    case raw(tag: UInt32, body: Data)

    var tag: UInt32 {
        switch self {
            case .slices: return CSIInfoTag.slices.rawValue
            case .metrics: return CSIInfoTag.metrics.rawValue
            case .compositing: return CSIInfoTag.compositing.rawValue
            case .uti: return CSIInfoTag.uti.rawValue
            case .orientation: return CSIInfoTag.orientation.rawValue
            case .bytesPerRow: return CSIInfoTag.bytesPerRow.rawValue
            case .internalLink: return CSIInfoTag.internalLink.rawValue
            case .alphaCroppedFrame: return CSIInfoTag.alphaCroppedFrame.rawValue
            case .layerReferences: return CSIInfoTag.layerReferences.rawValue
            case .nameContent: return CSIInfoTag.nameContent.rawValue
            case .physicalSize: return CSIInfoTag.physicalSize.rawValue
            case .property: return CSIInfoTag.property.rawValue
            case .recognitionObject: return CSIInfoTag.recognitionObject.rawValue
            case .glyphMetrics: return CSIInfoTag.glyphMetrics.rawValue
            case .glyphLayerInfo: return CSIInfoTag.glyphLayerInfo.rawValue
            case .layerLighting: return CSIInfoTag.layerLighting.rawValue
            case .layerSpecular: return CSIInfoTag.layerSpecular.rawValue
            case .layerRefraction: return CSIInfoTag.layerRefraction.rawValue
            case .raw(let tag, _): return tag
        }
    }


    // MARK: - Lifecycle

    init(from reader: inout ByteReader) throws(FormatError) {
        let tag: UInt32 = try reader.read()
        let declaredLength: UInt32 = try reader.read()

        guard tag != CSIInfoTag.glyphLayerInfo.rawValue else {
            self = .glyphLayerInfo(try reader.read(), declaredLength: declaredLength)
            return
        }

        let body = try reader.readBytes(Int(declaredLength))
        self = Self.laidOut(tag: tag, body: body, byteOrder: reader.byteOrder) ?? .raw(tag: tag, body: body)
    }

    func write(to writer: inout ByteWriter) {
        var body = ByteWriter(byteOrder: writer.byteOrder)
        var declaredLength: UInt32?

        switch self {
            case .slices(let chunk): body.write(chunk)
            case .metrics(let chunk): body.write(chunk)
            case .compositing(let chunk): body.write(chunk)
            case .uti(let chunk): body.write(chunk)
            case .orientation(let chunk): body.write(chunk)
            case .bytesPerRow(let chunk): body.write(chunk)
            case .internalLink(let chunk): body.write(chunk)
            case .alphaCroppedFrame(let chunk): body.write(chunk)
            case .layerReferences(let chunk): body.write(chunk)
            case .nameContent(let chunk): body.write(chunk)
            case .physicalSize(let chunk): body.write(chunk)
            case .property(let chunk): body.write(chunk)
            case .recognitionObject(let chunk): body.write(chunk)
            case .glyphMetrics(let chunk): body.write(chunk)
            case .layerLighting(let chunk): body.write(chunk)
            case .layerSpecular(let chunk): body.write(chunk)
            case .layerRefraction(let chunk): body.write(chunk)
            case .raw(_, let bytes): body.writeBytes(bytes)

            case .glyphLayerInfo(let chunk, let length):
                body.write(chunk)
                declaredLength = length
        }

        writer.write(tag)
        writer.write(declaredLength ?? UInt32(truncatingIfNeeded: body.data.count))
        writer.writeBytes(body.data)
    }


    // MARK: - Bodies

    private static func laidOut(tag: UInt32, body: Data, byteOrder: ByteOrder) -> CSIInfoChunk? {
        func read<T: BinaryLayout>(_ type: T.Type = T.self) -> T? {
            exact(type, body, byteOrder)
        }

        switch CSIInfoTag(rawValue: tag) {
            case .slices: return read().map(CSIInfoChunk.slices)
            case .metrics: return read().map(CSIInfoChunk.metrics)
            case .compositing: return read().map(CSIInfoChunk.compositing)
            case .uti: return read().map(CSIInfoChunk.uti)
            case .orientation: return read().map(CSIInfoChunk.orientation)
            case .bytesPerRow: return read().map(CSIInfoChunk.bytesPerRow)
            case .internalLink: return read().map(CSIInfoChunk.internalLink)
            case .alphaCroppedFrame: return read().map(CSIInfoChunk.alphaCroppedFrame)
            case .layerReferences: return read().map(CSIInfoChunk.layerReferences)
            case .nameContent: return read().map(CSIInfoChunk.nameContent)
            case .physicalSize: return read().map(CSIInfoChunk.physicalSize)
            case .property: return read().map(CSIInfoChunk.property)
            case .recognitionObject: return read().map(CSIInfoChunk.recognitionObject)
            case .glyphMetrics: return read().map(CSIInfoChunk.glyphMetrics)
            case .layerLighting: return read().map(CSIInfoChunk.layerLighting)
            case .layerSpecular: return read().map(CSIInfoChunk.layerSpecular)
            case .layerRefraction: return read().map(CSIInfoChunk.layerRefraction)
            case .glyphLayerInfo, .externalLink, .legacyLayerReferences, .texture, nil: return nil
        }
    }

    private static func exact<T: BinaryLayout>(_ type: T.Type, _ body: Data, _ byteOrder: ByteOrder) -> T? {
        var reader = ByteReader(body, byteOrder: byteOrder)
        guard let value = try? reader.read(T.self), reader.isAtEnd else { return nil }

        var writer = ByteWriter(byteOrder: byteOrder)
        writer.write(value)

        return writer.data == body ? value : nil
    }

}
