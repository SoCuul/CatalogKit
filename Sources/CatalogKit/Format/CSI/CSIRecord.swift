import Foundation

struct CSIRecord: BinaryLayout, Equatable, Sendable {

    var header: CSIHeader
    var infoList: CSIInfoList
    var payload: Data


    // MARK: - Lifecycle

    init(header: CSIHeader, infoList: CSIInfoList = CSIInfoList(), payload: Data = Data()) {
        self.header = header
        self.infoList = infoList
        self.payload = payload
    }

    init(from reader: inout ByteReader) throws(FormatError) {
        header = try reader.read()

        var list = try reader.subReader(length: Int(header.infoListLength))
        infoList = try list.read()
        payload = reader.readRemaining()
    }

    func write(to writer: inout ByteWriter) {
        var list = ByteWriter(byteOrder: writer.byteOrder)
        list.write(infoList)

        var header = header
        header.infoListLength = UInt32(truncatingIfNeeded: list.data.count)

        writer.write(header)
        writer.writeBytes(list.data)
        writer.writeBytes(payload)
    }

}
