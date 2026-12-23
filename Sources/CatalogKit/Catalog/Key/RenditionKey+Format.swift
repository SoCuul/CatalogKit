extension RenditionKey {

    /// Which attributes a catalog's keys carry, and what each stored number means.
    ///
    /// Storing a key drops any attribute its catalog's format has no slot for.
    public struct Format: Hashable, Sendable {

        // ProKit's classic, dark and gray looks number mini and large the other way round from CoreUI
        private static let looksSwappingSize: ClosedRange<UInt16> = 1 ... 3
        private static let swappedSizes: ClosedRange<UInt16> = 2 ... 3

        let ordinals: [UInt32]

        let numbering: Numbering

        /// Whether the keys are ProKit's, which number their attributes differently from CoreUI's.
        public var isProKit: Bool { numbering == .proKit }

        /// The attribute each slot of a stored key holds, in stored order.
        ///
        /// A slot whose ordinal has no ``Attribute`` is left out.
        public var attributes: [Attribute] {
            var attributes: [Attribute] = []
            for ordinal in ordinals {
                guard let attribute = attribute(at: ordinal) else { continue }

                attributes.append(attribute)
            }

            return attributes
        }


        // MARK: - Lifecycle

        init(ordinals: [UInt32], numbering: Numbering) {
            self.ordinals = ordinals
            self.numbering = numbering
        }

        init(_ format: KeyFormat) {
            self.init(ordinals: format.attributes, numbering: .coreUI)
        }

        init(proKit format: KeyFormat?, slotCount: Int) {
            self.init(
                ordinals: format?.attributes ?? Array(0 ..< UInt32(slotCount)),
                numbering: .proKit
            )
        }


        // MARK: - Stored Keys

        func key(_ stored: KeyTokens) -> RenditionKey {
            var key = RenditionKey()
            for (ordinal, value) in zip(ordinals, stored.values) {
                guard let attribute = attribute(at: ordinal) else { continue }

                key[attribute] = value
            }

            swapSizeIfNeeded(&key)

            return key
        }

        func stored(_ key: RenditionKey) -> KeyTokens {
            var key = key
            swapSizeIfNeeded(&key)

            var values: [UInt16] = []
            for ordinal in ordinals {
                values.append(attribute(at: ordinal).map { key[$0] } ?? 0)
            }

            return KeyTokens(values: values)
        }

        private func swapSizeIfNeeded(_ key: inout RenditionKey) {
            guard isProKit,
                  Self.looksSwappingSize.contains(key[.look]),
                  Self.swappedSizes.contains(key[.size])
                    else { return }

            key[.size] = Self.swappedSizes.lowerBound + Self.swappedSizes.upperBound - key[.size]
        }


        // MARK: - Sparse Keys

        func key(_ tokens: [KeyToken]) -> RenditionKey {
            var key = RenditionKey()
            for token in tokens {
                guard let attribute = Attribute(ordinal: token.attribute, in: numbering) else { continue }

                key[attribute] = token.value
            }

            return key
        }

        func tokens(_ key: RenditionKey) -> [KeyToken] {
            var tokens: [KeyToken] = []
            for (attribute, value) in key.pairs {
                guard let ordinal = attribute.ordinal(in: numbering) else { continue }

                tokens.append(KeyToken(attribute: ordinal, value: value))
            }

            return tokens
        }

        private func attribute(at ordinal: UInt32) -> Attribute? {
            guard let ordinal = UInt16(exactly: ordinal) else { return nil }

            return Attribute(ordinal: ordinal, in: numbering)
        }
    }

}
