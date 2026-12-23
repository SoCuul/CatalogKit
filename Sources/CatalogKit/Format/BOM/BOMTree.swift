import Foundation

struct BOMTree: Equatable, Sendable {

    struct Entry: Equatable, Sendable {

        var key: Data
        var value: Data

        init(key: Data, value: Data) {
            self.key = key
            self.value = value
        }

    }


    // MARK: -

    var entries: [Entry]


    // MARK: - Lifecycle

    init(entries: [Entry] = []) {
        self.entries = entries
    }

}
