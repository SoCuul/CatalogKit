import CCoreUI
import CoreGraphics
import Foundation

extension CSIGenerator {

    func record(
        preserving stored: CSIRecord,
        attributes: Rendition.Attributes,
        geometry: RenditionGeometry? = nil,
        amending amend: (inout CSIRecord) -> Void = { _ in }
    ) -> CSIRecord? {
        guard var record = try? CSIRecord(bytes: csiRepresentation(withCompression: true)) else { return nil }

        let written = Set(record.infoList.chunks.map(\.tag))
        var layerCount: Int?
        if case .layerReferences(let references) = record.chunk(.layerReferences) {
            layerCount = references.layers.count
        }

        for chunk in stored.infoList.chunks where !written.contains(chunk.tag) {
            switch CSIInfoTag(rawValue: chunk.tag) {
                // Both measure the payload the generator just packed
                case .bytesPerRow, .alphaCroppedFrame:
                    continue

                // CoreUI indexes the new layers by a carried table's own count, and throws past the end
                case .layerLighting, .layerSpecular, .layerRefraction:
                    guard chunk.layerCount == layerCount else { continue }

                default:
                    break
            }

            record.infoList.chunks.append(chunk)
        }

        record.utiType = attributes.utiType
        record.physicalSizeInMeters = attributes.physicalSizeInMeters
        record.properties = attributes.properties

        // The generator only takes this flag from macOS 13, so it's written into the header here
        if attributes.preserveForArchiveOnly {
            record.header.flags.insert(.preserveForArchiveOnly)
        }
        else {
            record.header.flags.remove(.preserveForArchiveOnly)
        }

        // An empty list means this kind carries no geometry, not that its chunks should go
        if let geometry {
            if !geometry.slicing.rects.isEmpty { record.sliceRects = geometry.slicing.rects }
            if !geometry.metrics.entries.isEmpty { record.metricsEntries = geometry.metrics.entries }
        }

        amend(&record)
        return record
    }

    func applyCommon(rendition: Rendition, stored: CSIRecord) {
        // The record's name is the asset's source filename, not the name the catalog lists it under
        name = stored.internalName ?? rendition.name
        blendMode = rendition.attributes.blendMode.rawValue
        exifOrientation = Int32(truncatingIfNeeded: rendition.payloadInfo.orientation.rawValue)
        opacity = rendition.attributes.opacity
        templateRenderingMode = Int64(rendition.attributes.templateRenderingMode.rawValue)
        utiType = rendition.attributes.utiType
        isExcludedFromContrastFilter = rendition.attributes.isExcludedFromContrastFilter
        isVectorBased = rendition.payloadInfo.isVectorBased
        colorSpaceID = Int16(truncatingIfNeeded: rendition.payloadInfo.colorSpaceID)
        isTintable = rendition.attributes.isTintable
        isFlippable = rendition.attributes.isFlippable
        optOutOfThinning = rendition.attributes.optOutOfThinning
        preservedVectorRepresentation = rendition.attributes.preservedVectorRepresentation
        physicalSizeInMeters = rendition.attributes.physicalSizeInMeters

        // CoreUI's `scale()` reports 1.0 for a stored 0, and the generator writes hundredths
        scaleFactor = stored.header.scaleFactor / 100

        // `compressionType` stays unset, since CoreUI picks a bitmap's codec itself.
        // `isFPO` stays unwritten, since CoreUI no longer has a setter for it.
    }

    func applyCompressionPermissions(rendition: Rendition) {
        switch rendition.payloadInfo.compression {
            case .deepmap2: allowsDeepmap2ImageCompression = true
            case .deepmapLZFSE: allowsDeepmapImageCompression = true
            case .paletteImage: allowsPaletteImageCompression = true
            case .hevc: allowsHevcCompression = true
            case .blurred: compressionType = CSICompressionIntent.blurred.rawValue
            default: break
        }
    }

    func applyGlyphMetrics(_ metrics: SVGDocument.GlyphMetrics) {
        baseline = Float(metrics.baseline)
        capHeight = Float(metrics.capLine)
        standardVectorSize = UInt32(metrics.referencePointSize)
        vectorSizes = metrics.availableSizes.map { NSNumber(value: $0) }
        alignmentRectInsets = _cuiEdgeInsets(
            top: metrics.alignmentRectInsets.top,
            left: metrics.alignmentRectInsets.left,
            bottom: metrics.alignmentRectInsets.bottom,
            right: metrics.alignmentRectInsets.right
        )
        templateVersion = Float(metrics.templateVersion)
        isInterpolatable = metrics.isInterpolatable
    }

    func applyLayerReferences(from raw: CUIThemeRendition) {
        guard let references = raw.layerReferences() as? [NSObject] else { return }

        for reference in references {
            addLayerReference(reference)
        }
    }

    func applyGeometry(_ geometry: RenditionGeometry, canvasSize: CGSize) {
        if geometry.slicing.rects.isEmpty {
            addSliceRect(CGRect(origin: .zero, size: canvasSize))
        }

        applyStoredGeometry(geometry)
    }

    func applyStoredGeometry(_ geometry: RenditionGeometry) {
        var record = CSIRecord(header: CSIHeader(layout: 0))
        record.sliceRects = geometry.slicing.rects
        record.metricsEntries = geometry.metrics.entries

        if case .slices(let slices) = record.chunk(.slices) { addSlices(slices) }
        if case .metrics(let metrics) = record.chunk(.metrics) { addMetrics(metrics) }
    }

}


extension CSIInfoChunk {

    fileprivate var layerCount: Int? {
        switch self {
            case .layerLighting(let table): return table.layers.count
            case .layerSpecular(let table): return table.layers.count
            case .layerRefraction(let table): return table.layers.count
            case .raw(_, let body): return body.readLE(at: 0, as: UInt32.self).map(Int.init)
            default: return nil
        }
    }

}
