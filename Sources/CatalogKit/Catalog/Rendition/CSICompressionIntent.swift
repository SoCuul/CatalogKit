import Foundation

/// The compression an encoder is asked for, which the record may end up declaring differently.
///
/// It and ``CSICompression`` are different enumerations sharing small integers: `CSICompression.lzfse` is 4, and 4 here is ``gpuOptimizedBest``.
/// Names and display strings match Xcode's asset catalog inspector.
public enum CSICompressionIntent: Int64, Hashable, Sendable, CustomStringConvertible {

    case automatic = 0
    case none = 1
    case lossless = 2
    case lossy = 3
    case gpuOptimizedBest = 4
    case gpuOptimizedSmallest = 5
    case blurred = 6
    case compact = 7

    /// Xcode's label for it, as shown in the asset catalog inspector.
    public var description: String {
        switch self {
            case .automatic: return "Automatic"
            case .none: return "None"
            case .lossless: return "Lossless"
            case .lossy: return "Basic"
            case .gpuOptimizedBest: return "GPU Best Quality"
            case .gpuOptimizedSmallest: return "GPU Smallest Size"
            case .blurred: return "Blurred"
            case .compact: return "Compact"
        }
    }

}
