struct CSIHeader: BinaryLayout, Equatable, Sendable {

    struct Flags: OptionSet, Hashable, Sendable {

        static let isFPO = Flags(rawValue: 1 << 0)
        static let isExcludedFromContrastFilter = Flags(rawValue: 1 << 1)
        static let isVectorBased = Flags(rawValue: 1 << 2)
        static let optOutOfThinning = Flags(rawValue: 1 << 5)
        static let isFlippable = Flags(rawValue: 1 << 6)
        static let isTintable = Flags(rawValue: 1 << 7)
        static let preservedVectorRepresentation = Flags(rawValue: 1 << 8)
        static let preserveForArchiveOnly = Flags(rawValue: 1 << 9)

        var rawValue: UInt32

        var templateRenderingMode: UInt32 {
            get { (rawValue >> 3) & 0b11 }
            set { rawValue = (rawValue & ~(0b11 << 3)) | ((newValue & 0b11) << 3) }
        }

    }


    // MARK: -

    static let tag = "CTSI".fourCC

    static let proKitTag = "PKSI".fourCC
    static let nameLength = 128

    var tag: UInt32
    var version: UInt32
    var flags: Flags
    var width: UInt32
    var height: UInt32

    var scaleFactor: UInt32
    var pixelFormat: UInt32

    var colorSpace: UInt32
    var modificationDate: UInt32
    var layout: UInt16
    var reserved: UInt16
    var name: PaddedString

    var infoListLength: UInt32
    var bitmapReserved: UInt32

    var bitmapEndOffsets: [UInt32]

    var colorSpaceID: UInt32 { colorSpace & 0xF }


    // MARK: - Lifecycle

    init(
        tag: UInt32 = CSIHeader.tag,
        version: UInt32 = 1,
        flags: Flags = [],
        width: UInt32 = 0,
        height: UInt32 = 0,
        scaleFactor: UInt32 = 100,
        pixelFormat: UInt32 = 0,
        colorSpace: UInt32 = 0,
        modificationDate: UInt32 = 0,
        layout: UInt16,
        reserved: UInt16 = 0,
        name: PaddedString = PaddedString("", length: CSIHeader.nameLength),
        infoListLength: UInt32 = 0,
        bitmapReserved: UInt32 = 0,
        bitmapEndOffsets: [UInt32] = [0]
    ) {
        self.tag = tag
        self.version = version
        self.flags = flags
        self.width = width
        self.height = height
        self.scaleFactor = scaleFactor
        self.pixelFormat = pixelFormat
        self.colorSpace = colorSpace
        self.modificationDate = modificationDate
        self.layout = layout
        self.reserved = reserved
        self.name = name
        self.infoListLength = infoListLength
        self.bitmapReserved = bitmapReserved
        self.bitmapEndOffsets = bitmapEndOffsets
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        version = try reader.read()
        flags = Flags(rawValue: try reader.read())
        width = try reader.read()
        height = try reader.read()
        scaleFactor = try reader.read()
        pixelFormat = try reader.read()
        colorSpace = try reader.read()
        modificationDate = try reader.read()
        layout = try reader.read()
        reserved = try reader.read()
        name = try reader.read(length: Self.nameLength)
        infoListLength = try reader.read()

        let bitmapCount: UInt32 = try reader.read()
        bitmapReserved = try reader.read()
        bitmapEndOffsets = try reader.readArray(count: Int(bitmapCount))
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(version)
        writer.write(flags.rawValue)
        writer.write(width)
        writer.write(height)
        writer.write(scaleFactor)
        writer.write(pixelFormat)
        writer.write(colorSpace)
        writer.write(modificationDate)
        writer.write(layout)
        writer.write(reserved)
        writer.write(name)
        writer.write(infoListLength)
        writer.write(UInt32(truncatingIfNeeded: bitmapEndOffsets.count))
        writer.write(bitmapReserved)
        writer.write(bitmapEndOffsets)
    }

}
