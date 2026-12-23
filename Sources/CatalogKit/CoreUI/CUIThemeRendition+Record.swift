import CCoreUI
import Foundation

extension CUIThemeRendition {

    static func renditionClass(layout: UInt16, pixelFormat: UInt32) -> CUIThemeRendition.Type? {
        renditionClass(forRenditionType: Int64(layout), andPixelFormat: pixelFormat) as? CUIThemeRendition.Type
    }

    static func reading(_ record: Data, key: [KeyToken], distilledVersion: UInt32) -> CUIThemeRendition? {
        key.withKeyList { keyList in
            if #available(macOS 14.0, *) {
                return CUIThemeRendition(csiData: record, forKey: keyList, version: distilledVersion)
            }
            else {
                return CUIThemeRendition(csiData: record, forKey: keyList)
            }
        }
    }

}
