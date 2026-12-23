import CCoreUI

extension Array where Element == KeyToken {

    init(keyList: UnsafePointer<_renditionkeytoken>) {
        self.init()

        var cursor = keyList
        while cursor.pointee.identifier != 0 {
            append(KeyToken(attribute: cursor.pointee.identifier, value: cursor.pointee.value))
            cursor += 1
        }
    }

    func withKeyList<T>(_ body: (UnsafePointer<_renditionkeytoken>) -> T) -> T {
        var list = map { _renditionkeytoken(identifier: $0.attribute, value: $0.value) }
        list.append(_renditionkeytoken(identifier: 0, value: 0))

        return list.withUnsafeBufferPointer { body($0.baseAddress!) }
    }

}
