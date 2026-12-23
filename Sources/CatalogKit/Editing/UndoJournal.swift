import Foundation

struct UndoJournal {

    struct Entry: Equatable {
        var write: StoreWrite

        var inverse: StoreWrite?
    }

    private(set) var entries: [Entry] = []

    var writes: [StoreWrite] { entries.map(\.write) }


    // MARK: - Writing

    mutating func commit(_ write: StoreWrite, undoneBy inverse: StoreWrite? = nil, to store: RecordStore) -> Bool {
        var inverse = inverse
        switch write {
            case .record(let key, _): inverse = .record(key, store.record(forKey: key))
            case .facet(let name, _): inverse = .facet(name, store.facet(named: name))
            default: break
        }

        // Removing a name that isn't there is refused, and leaves nothing to take back
        if case .facet(_, nil) = write, case .facet(_, nil) = inverse { return true }
        guard store.apply(write) else { return false }

        entries.append(Entry(write: write, inverse: inverse))
        return true
    }

    func revert(on store: RecordStore) -> UndoJournal {
        var redo = UndoJournal()
        for entry in entries.reversed() {
            guard let inverse = entry.inverse else { continue }

            _ = store.apply(inverse)
            redo.entries.append(Entry(write: inverse, inverse: entry.write))
        }

        return redo
    }

}
