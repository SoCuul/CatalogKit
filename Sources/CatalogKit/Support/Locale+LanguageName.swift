import Foundation

extension Locale {

    /// Names a language in this locale, followed by its code, such as `French (fr)`.
    ///
    /// - Returns: The code alone when the locale has no name for it.
    public func languageName(_ code: String) -> String {
        guard let name = localizedString(forIdentifier: code) else { return code }

        return "\(name) (\(code))"
    }

}
