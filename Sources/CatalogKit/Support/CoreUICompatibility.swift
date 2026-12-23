import Foundation

/// CoreUI features this macOS doesn't implement, usually because they arrived in a newer release than the one running.
///
/// A feature is added the first time reading or editing a catalog needs it.
public final class CoreUICompatibility: @unchecked Sendable {

    public static let shared = CoreUICompatibility()

    private let lock = NSLock()
    private var _missingFeatures: Set<String> = []

    /// The missing features found so far, each as a readable description.
    public var missingFeatures: Set<String> {
        lock.lock()
        defer { lock.unlock() }
        return _missingFeatures
    }

    private init() {}

    func reportMissing(_ description: String) {
        lock.lock()
        _missingFeatures.insert(description)
        lock.unlock()
    }

}
