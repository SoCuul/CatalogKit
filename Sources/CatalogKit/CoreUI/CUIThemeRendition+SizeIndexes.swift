import CCoreUI
import Foundation

extension CUIThemeRendition {

    struct SizeIndex: Equatable {
        var size: CGSize
        var index: Int
        var idiom: Int
        var subtype: Int
    }

    var sizeIndexEntries: [SizeIndex] {
        guard let entries = sizeIndexes() as? [NSObject] else { return [] }

        var sizes: [SizeIndex] = []
        for entry in entries {
            sizes.append(SizeIndex(
                size: (entry.value(forKey: "size") as? NSValue)?.sizeValue ?? .zero,
                index: (entry.value(forKey: "index") as? NSNumber)?.intValue ?? 0,
                idiom: (entry.value(forKey: "idiom") as? NSNumber)?.intValue ?? 0,
                subtype: (entry.value(forKey: "subtype") as? NSNumber)?.intValue ?? 0
            ))
        }

        return sizes
    }

}
