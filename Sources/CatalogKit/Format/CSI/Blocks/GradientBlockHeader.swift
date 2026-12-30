struct GradientBlockHeader: BinaryLayout, Equatable, Sendable {

    static let tag = "GRAD".fourCC

    var tag: UInt32
    var isDithered: UInt32
    var nodeLength: UInt32

    var style: UInt32
    var version: UInt32
    var blendMode: UInt32

    var fillColor: [Float64]
    var drawingAngle: Float32
    var smoothingCoefficient: Float32

    var colorStopCount: UInt32
    var colorMidpointCount: UInt32
    var opacityStopCount: UInt32
    var opacityMidpointCount: UInt32

    var isEmpty: Bool { nodeLength == 0 && colorStopCount == 0 && opacityStopCount == 0 }


    // MARK: - Lifecycle

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        isDithered = try reader.read()
        nodeLength = try reader.read()
        style = try reader.read()
        version = try reader.read()
        blendMode = try reader.read()

        var components: [Float64] = []
        for _ in 0 ..< 4 {
            components.append(try reader.readFloat64())
        }
        fillColor = components
        drawingAngle = try reader.readFloat32()
        smoothingCoefficient = try reader.readFloat32()

        colorStopCount = try reader.read()
        colorMidpointCount = try reader.read()
        opacityStopCount = try reader.read()
        opacityMidpointCount = try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(isDithered)
        writer.write(nodeLength)
        writer.write(style)
        writer.write(version)
        writer.write(blendMode)

        for component in fillColor { writer.write(component) }
        writer.write(drawingAngle)
        writer.write(smoothingCoefficient)

        writer.write(colorStopCount)
        writer.write(colorMidpointCount)
        writer.write(opacityStopCount)
        writer.write(opacityMidpointCount)
    }

}
