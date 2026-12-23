import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

struct ImageContainer: Hashable, Sendable {

    private static let fallback = UTType.png

    private static let qualities: [Double] = [0.95, 0.9, 0.85, 0.8, 0.7, 0.6]

    let type: UTType

    init?(pixelFormat: Rendition.PayloadInfo.PixelFormat) {
        switch pixelFormat {
            case .jpeg: type = .jpeg
            case .heif: type = .heic
            default: return nil
        }
    }

    init?(file data: Data) {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let identifier = CGImageSourceGetType(source) as String?,
              let type = UTType(identifier)
        else { return nil }

        self.type = type
    }

    private var writableType: UTType {
        let writable = CGImageDestinationCopyTypeIdentifiers() as? [String] ?? []
        return writable.contains(type.identifier) ? type : Self.fallback
    }

    func encode(_ image: CGImage, budget: Int? = nil) -> Data? {
        let type = writableType
        guard type.conforms(to: .jpeg) || type.conforms(to: .heic) else {
            return image.fileData(as: type)
        }

        var smallest: Data?

        for quality in Self.qualities {
            guard let data = image.fileData(as: type, properties: [kCGImageDestinationLossyCompressionQuality: quality])
                else { continue }

            smallest = data
            if let budget, data.count > budget { continue }

            return data
        }

        return smallest
    }

}
