import CQuartzCore
import Foundation

extension RenditionContent {

    /// Raw bytes as whichever content they hold:
    /// a mica when `utiType` names one or CoreAnimation reads them as an archive, and an opaque blob otherwise.
    public init(rawPayload data: Data, utiType: String? = nil) {
        // Some archives carry no UTI, so fall back to asking CoreAnimation whether it parses
        if utiType == CSIRecord.micaUTI || (try? CAPackage(data: data, type: kCAPackageTypeArchive, options: nil)) != nil {
            self = .mica(data)
        }
        else {
            self = .rawData(data)
        }
    }

    /// The bytes an opaque payload carries, whether raw data or a Mica archive.
    public var rawPayload: Data? {
        switch self {
            case .mica(let data), .rawData(let data): return data
            default: return nil
        }
    }

    /// The layer tree a `.mica` archive holds and whether it was authored y-down, or nil when the bytes aren't ones CoreAnimation reads.
    ///
    /// The flip belongs to the package, not to the root layer.
    public var micaArchive: (rootLayer: CALayer, isGeometryFlipped: Bool)? {
        guard case .mica(let data) = self else { return nil }
        guard let package = try? CAPackage(data: data, type: kCAPackageTypeArchive, options: nil),
              let root = package.rootLayer
                else { return nil }

        return (root, package.isGeometryFlipped)
    }

    /// The layer tree a `.mica` archive holds, or nil when the bytes aren't one CoreAnimation reads.
    ///
    /// See ``micaArchive`` for the flip that goes with it.
    public var micaRootLayer: CALayer? { micaArchive?.rootLayer }

}
