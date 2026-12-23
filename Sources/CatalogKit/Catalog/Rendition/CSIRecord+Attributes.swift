import CoreGraphics
import Foundation

// Every setter in this file skips a value that already reads back as assigned, so an edit rewrites only its own field

extension CSIRecord {

    var attributes: Rendition.Attributes {
        get {
            var attributes = Rendition.Attributes()
            attributes.headerFlags = header.flags
            attributes.blendMode = compositing.blendMode
            attributes.opacity = compositing.opacity
            attributes.utiType = utiIdentifier
            attributes.properties = properties
            attributes.physicalSizeInMeters = physicalSizeInMeters
            attributes.recognitionObjectTransformation = recognitionObjectTransformation
            attributes.geometry = RenditionGeometry(
                slicing: RenditionSlicing(layout: slicingMode ?? linkedSlicingMode, rects: sliceRects),
                metrics: RenditionMetrics(entries: metricsEntries)
            )

            return attributes
        }
        set {
            header.flags = newValue.headerFlags
            compositing = (newValue.blendMode, newValue.opacity)
            utiType = newValue.utiType
            properties = newValue.properties
            physicalSizeInMeters = newValue.physicalSizeInMeters
            recognitionObjectTransformation = newValue.recognitionObjectTransformation
            sliceRects = newValue.geometry.slicing.rects
            metricsEntries = newValue.geometry.metrics.entries

            // Only a slicing mode is an attribute: a class selector, or a packed member's link class, stays as it is
            if let stored = slicingMode, let mode = newValue.geometry.slicing.layout, mode != stored {
                header.layout = mode.rawValue
            }
        }
    }

    var slicingMode: SlicingMode? {
        CSILayout(rawValue: header.layout)?.slicingMode
    }

    var internalName: String? {
        get {
            let name = header.name.string
            return name.isEmpty ? nil : name
        }
        set {
            guard let newValue, newValue != internalName else { return }

            // One byte short of the field, which has to end on a NUL
            let bytes = Data(newValue.utf8.prefix(CSIHeader.nameLength - 1))
            header.name = PaddedString(String(decoding: bytes, as: UTF8.self), length: CSIHeader.nameLength)
        }
    }

}


// MARK: - Info List

extension CSIRecord {

    var compositing: (blendMode: Rendition.Attributes.BlendMode, opacity: Double) {
        get {
            guard case .compositing(let chunk) = chunk(.compositing) else { return (.known(.normal), 1) }

            return (Rendition.Attributes.BlendMode(rawValue: Int32(bitPattern: chunk.blendMode)), Double(chunk.opacity))
        }
        set {
            guard newValue != compositing else { return }

            setChunk(.compositing(CompositingChunk(
                blendMode: UInt32(bitPattern: newValue.blendMode.rawValue),
                opacity: Float(newValue.opacity)
            )))
        }
    }

    var utiType: String? {
        get { utiIdentifier }
        set {
            guard newValue != utiIdentifier else { return }
            guard let newValue else { return removeChunk(.uti) }

            setChunk(.uti(UTIChunk(identifier: PaddedString(bytes: Data(newValue.utf8) + [0]))))
        }
    }

    var physicalSizeInMeters: CGSize {
        get {
            guard case .physicalSize(let chunk) = chunk(.physicalSize) else { return .zero }

            return CGSize(width: Double(chunk.width), height: Double(chunk.height))
        }
        set {
            guard newValue != physicalSizeInMeters else { return }
            guard newValue != .zero else { return removeChunk(.physicalSize) }

            setChunk(.physicalSize(PhysicalSizeChunk(width: Float(newValue.width), height: Float(newValue.height))))
        }
    }

    var recognitionObjectTransformation: RecognitionObjectTransformation? {
        get {
            guard case .recognitionObject(let chunk) = chunk(.recognitionObject),
                  chunk.matrix.count == RecognitionObjectChunk.scalarCount
                    else { return nil }

            var columns: [SIMD4<Float>] = []
            for start in stride(from: 0, to: RecognitionObjectChunk.scalarCount, by: 4) {
                columns.append(SIMD4(chunk.matrix[start], chunk.matrix[start + 1], chunk.matrix[start + 2], chunk.matrix[start + 3]))
            }

            return RecognitionObjectTransformation(columns: columns)
        }
        set {
            guard newValue != recognitionObjectTransformation else { return }
            guard let newValue else { return removeChunk(.recognitionObject) }

            var matrix: [Float] = []
            for column in newValue.columns {
                matrix += [column.x, column.y, column.z, column.w]
            }

            setChunk(.recognitionObject(RecognitionObjectChunk(matrix: matrix)))
        }
    }

    var glyphLayerInfo: (renderingMode: Int64, multicolor: Bool, hierarchical: Bool) {
        get {
            guard case .glyphLayerInfo(let chunk, _) = chunk(.glyphLayerInfo) else { return (0, true, true) }

            return (Int64(chunk.renderingMode), chunk.flags & 1 != 0, chunk.flags & 2 != 0)
        }
        set {
            guard newValue != glyphLayerInfo else { return }

            var length = UInt32(GlyphLayerInfoChunk.length)
            if case .glyphLayerInfo(_, let declared) = chunk(.glyphLayerInfo) { length = declared }

            let info = GlyphLayerInfoChunk(
                renderingMode: UInt32(truncatingIfNeeded: newValue.renderingMode),
                flags: (newValue.multicolor ? 1 : 0) | (newValue.hierarchical ? 2 : 0)
            )
            setChunk(.glyphLayerInfo(info, declaredLength: length))
        }
    }

    var alphaCroppedFrame: (uncroppedSize: CGSize, croppedRect: CGRect)? {
        get {
            guard case .alphaCroppedFrame(let chunk) = chunk(.alphaCroppedFrame) else { return nil }

            return (CGSize(width: Int(chunk.uncroppedWidth), height: Int(chunk.uncroppedHeight)), chunk.croppedFrame.unsignedRect)
        }
        set {
            guard let newValue, case .alphaCroppedFrame(var chunk) = chunk(.alphaCroppedFrame) else { return }

            chunk.uncroppedWidth = UInt32(clamping: newValue.uncroppedSize.width)
            chunk.uncroppedHeight = UInt32(clamping: newValue.uncroppedSize.height)
            chunk.croppedFrame = CSIRect(unsigned: newValue.croppedRect)
            setChunk(.alphaCroppedFrame(chunk))
        }
    }

}


// MARK: - Geometry

extension CSIRecord {

    var sliceRects: [CGRect] {
        get {
            guard case .slices(let chunk) = chunk(.slices) else { return [] }

            return chunk.rects.map(\.signedRect)
        }
        set {
            guard newValue != sliceRects else { return }
            guard !newValue.isEmpty else { return removeChunk(.slices) }

            setChunk(.slices(SlicesChunk(rects: newValue.map { CSIRect(signed: $0) })))
        }
    }

    var metricsEntries: [RenditionMetrics.Entry] {
        get {
            guard case .metrics(let chunk) = chunk(.metrics) else { return [] }

            return chunk.entries.map { entry in
                RenditionMetrics.Entry(
                    insets: NSEdgeInsets(
                        top: CGFloat(entry.top),
                        left: CGFloat(entry.left),
                        bottom: CGFloat(entry.bottom),
                        right: CGFloat(entry.right)
                    ),
                    innerSize: CGSize(width: Int(entry.width), height: Int(entry.height))
                )
            }
        }
        set {
            guard newValue != metricsEntries else { return }
            guard !newValue.isEmpty else { return removeChunk(.metrics) }

            setChunk(.metrics(MetricsChunk(entries: newValue.map { entry in
                MetricsChunk.Entry(
                    left: Int32(clamping: entry.insets.left),
                    top: Int32(clamping: entry.insets.top),
                    right: Int32(clamping: entry.insets.right),
                    bottom: Int32(clamping: entry.insets.bottom),
                    width: Int32(clamping: entry.innerSize.width),
                    height: Int32(clamping: entry.innerSize.height)
                )
            })))
        }
    }

}


// MARK: - Internal Link

extension CSIRecord {

    var internalLink: InternalLinkBlock? {
        guard case .internalLink(let block) = chunk(.internalLink) else { return nil }

        return block
    }

    var linkedFrame: CGRect? {
        get { internalLink?.frame.unsignedRect }
        set {
            guard let newValue, newValue != linkedFrame, var block = internalLink else { return }

            block.frame = CSIRect(unsigned: newValue)
            setChunk(.internalLink(block))

            header.width = block.frame.width
            header.height = block.frame.height
        }
    }

    var linkedKey: [KeyToken]? {
        get { internalLink?.key.tokens }
        set {
            guard let newValue, newValue != linkedKey, var block = internalLink else { return }

            block.key = LinkKey(tokens: newValue)
            setChunk(.internalLink(block))
        }
    }

    var linkedSlicingMode: SlicingMode? {
        internalLink.flatMap { SlicingMode(rawValue: $0.slicingLayout) }
    }

}


// MARK: - Properties

extension CSIRecord {

    var properties: [RenditionProperty] {
        get {
            var properties: [RenditionProperty] = []
            for chunk in infoList.chunks {
                guard case .property(let property) = chunk else { continue }

                properties.append(RenditionProperty(property))
            }

            return properties
        }
        set {
            guard newValue != properties else { return }

            var slots: [Int] = []
            var original: [RenditionProperty: PropertyChunk] = [:]

            for (index, chunk) in infoList.chunks.enumerated() {
                guard case .property(let property) = chunk else { continue }

                slots.append(index)

                let modeled = RenditionProperty(property)
                if original[modeled] == nil { original[modeled] = property }
            }

            let chunks = newValue.map { original[$0] ?? PropertyChunk($0) }

            for (slot, chunk) in zip(slots, chunks) {
                infoList.chunks[slot] = .property(chunk)
            }

            if chunks.count < slots.count {
                for slot in slots[chunks.count...].reversed() {
                    infoList.chunks.remove(at: slot)
                }
            }
            else {
                for chunk in chunks[slots.count...] {
                    infoList.chunks.append(.property(chunk))
                }
            }
        }
    }

}


// MARK: - Payload

extension CSIRecord {

    var systemColor: (name: String?, substitute: Bool)? {
        var reader = ByteReader(payload)
        guard let color = try? reader.read(ColorBlock.self), color.tag == ColorBlock.tag else { return nil }

        let substitute = (color.flags >> 8) & 0b111 != 0

        guard let name = try? reader.read(ColorNameBlock.self), name.tag == ColorBlock.tag, name.version == 1 else {
            return (nil, substitute)
        }

        return (name.name.bytes.string, substitute)
    }

    mutating func replacePayload(with bytes: Data) -> Bool {
        guard header.bitmapEndOffsets.count == 1 else { return false }

        header.bitmapEndOffsets[0] = UInt32(truncatingIfNeeded: bytes.count)
        payload = bytes

        return true
    }

}


// MARK: - Chunks

extension CSIRecord {

    func chunk(_ tag: CSIInfoTag) -> CSIInfoChunk? {
        infoList.chunks.first { $0.tag == tag.rawValue }
    }

    mutating func setChunk(_ chunk: CSIInfoChunk) {
        if let index = infoList.chunks.firstIndex(where: { $0.tag == chunk.tag }) {
            infoList.chunks[index] = chunk
        }
        else {
            infoList.chunks.append(chunk)
        }
    }

    mutating func removeChunk(_ tag: CSIInfoTag) {
        guard let index = infoList.chunks.firstIndex(where: { $0.tag == tag.rawValue }) else { return }

        infoList.chunks.remove(at: index)
    }

}


// MARK: - Rects

extension CSIRect {

    var signedRect: CGRect {
        CGRect(x: Int(x), y: Int(y), width: Int(Int32(bitPattern: width)), height: Int(Int32(bitPattern: height)))
    }

    var unsignedRect: CGRect {
        CGRect(x: Int(UInt32(bitPattern: x)), y: Int(UInt32(bitPattern: y)), width: Int(width), height: Int(height))
    }

    init(signed rect: CGRect) {
        self.init(
            x: Int32(clamping: rect.minX),
            y: Int32(clamping: rect.minY),
            width: UInt32(bitPattern: Int32(clamping: rect.width)),
            height: UInt32(bitPattern: Int32(clamping: rect.height))
        )
    }

    init(unsigned rect: CGRect) {
        self.init(
            x: Int32(bitPattern: UInt32(clamping: rect.minX)),
            y: Int32(bitPattern: UInt32(clamping: rect.minY)),
            width: UInt32(clamping: rect.width),
            height: UInt32(clamping: rect.height)
        )
    }

}


extension FixedWidthInteger {

    init(clamping value: CGFloat) {
        guard value.isFinite else {
            self = value.isNaN ? 0 : (value < 0 ? .min : .max)
            return
        }

        self = Self(exactly: value.rounded(.towardZero)) ?? (value < 0 ? .min : .max)
    }

}
