extension KeyFormat {

    func applying(_ workaround: KeyFormatWorkaround) -> KeyFormat {
        var format = self
        for (slot, attribute) in workaround.attributes.enumerated() where attribute != 0 && slot < attributes.count {
            format.attributes[slot] = attribute
        }

        return format
    }

}
