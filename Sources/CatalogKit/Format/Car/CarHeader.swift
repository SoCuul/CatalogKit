import Foundation

struct CarHeader: BinaryLayout, Equatable, Sendable {

    static let coreUITag = "CTAR".fourCC

    static let proKitTag = "PCAS".fourCC

    static let mainVersionLength = 128
    static let versionLength = 256
    static let uuidLength = 16

    var tag: UInt32

    var coreUIVersion: UInt32

    var storageVersion: UInt32

    var storageTimestamp: UInt32

    var renditionCount: UInt32
    var mainVersion: PaddedString
    var version: PaddedString
    var uuid: Data?
    var associatedChecksum: UInt32?

    var schemaVersion: UInt32?

    var colorSpaceID: UInt32?
    var keySemantics: UInt32?

    var trailing: Data


    // MARK: - Lifecycle

    init(
        tag: UInt32 = CarHeader.coreUITag,
        coreUIVersion: UInt32,
        storageVersion: UInt32,
        storageTimestamp: UInt32,
        renditionCount: UInt32,
        mainVersion: PaddedString,
        version: PaddedString,
        uuid: Data? = Data(count: CarHeader.uuidLength),
        associatedChecksum: UInt32? = 0,
        schemaVersion: UInt32? = 0,
        colorSpaceID: UInt32? = 0,
        keySemantics: UInt32? = 0,
        trailing: Data = Data()
    ) {
        self.tag = tag
        self.coreUIVersion = coreUIVersion
        self.storageVersion = storageVersion
        self.storageTimestamp = storageTimestamp
        self.renditionCount = renditionCount
        self.mainVersion = mainVersion
        self.version = version
        self.uuid = uuid
        self.associatedChecksum = associatedChecksum
        self.schemaVersion = schemaVersion
        self.colorSpaceID = colorSpaceID
        self.keySemantics = keySemantics
        self.trailing = trailing
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        tag = try reader.read()
        coreUIVersion = try reader.read()
        storageVersion = try reader.read()
        storageTimestamp = try reader.read()
        renditionCount = try reader.read()
        mainVersion = try reader.read(length: Self.mainVersionLength)
        version = try reader.read(length: Self.versionLength)

        uuid = reader.remaining >= Self.uuidLength ? try reader.readBytes(Self.uuidLength) : nil
        associatedChecksum = try Self.readWord(&reader, after: uuid)
        schemaVersion = try Self.readWord(&reader, after: associatedChecksum)
        colorSpaceID = try Self.readWord(&reader, after: schemaVersion)
        keySemantics = try Self.readWord(&reader, after: colorSpaceID)
        trailing = reader.readRemaining()
    }

    private static func readWord<Previous>(
        _ reader: inout ByteReader,
        after previous: Previous?
    ) throws(FormatError) -> UInt32? {
        guard previous != nil, reader.remaining >= 4 else { return nil }

        return try reader.read()
    }

    func write(to writer: inout ByteWriter) {
        writer.write(tag)
        writer.write(coreUIVersion)
        writer.write(storageVersion)
        writer.write(storageTimestamp)
        writer.write(renditionCount)
        writer.write(mainVersion)
        writer.write(version)

        if let uuid {
            writer.writeBytes(uuid)

            let words = [associatedChecksum, schemaVersion, colorSpaceID, keySemantics]
            for case let word? in words.prefix(while: { $0 != nil }) {
                writer.write(word)
            }
        }

        writer.writeBytes(trailing)
    }

}
