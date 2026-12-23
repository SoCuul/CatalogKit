import Foundation

/// A type that can describe itself fully to a user.
public protocol Describable {

    /// A short name, for a label or a column header.
    var title: String { get }

    /// A sentence saying what it is, for a tooltip or a help panel.
    var description: String { get }

}
