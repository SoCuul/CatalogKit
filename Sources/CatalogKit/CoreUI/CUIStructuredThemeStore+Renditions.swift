import CCoreUI

extension CUIStructuredThemeStore {

    func rendition(forKey key: [KeyToken]) -> CUIThemeRendition? {
        key.withKeyList { rendition(withKey: $0) }
    }

}
