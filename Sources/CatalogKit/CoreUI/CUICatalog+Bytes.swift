import CCoreUI
import Foundation

extension CUICatalog {

    private static var bytesKey: UInt8 = 0

    static func overBytes(at url: URL) -> (catalog: CUICatalog, themeStore: CUIStructuredThemeStore)? {
        // Opened by URL, CoreUI hands out records that point into a mapping they don't own
        guard let bytes = try? NSData(contentsOf: url, options: .alwaysMapped),
              let catalog = try? CUICatalog(bytes: bytes.bytes, length: UInt64(bytes.length)),
              let themeStore = catalog._themeStore()
                else { return nil }

        // The storage reads these bytes in place, and CoreUI releases the store after the catalog
        objc_setAssociatedObject(themeStore, &bytesKey, bytes, .OBJC_ASSOCIATION_RETAIN)
        return (catalog, themeStore)
    }

}
