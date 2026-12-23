struct RenditionIndex {

    private(set) var keysByName: [String: [RenditionKey]] = [:]
    private(set) var keysByKind: [Rendition.Kind: [RenditionKey]] = [:]
    private(set) var keysByIdentifier: [UInt16: [RenditionKey]] = [:]

    private var referrersByReference: [RenditionKey: [RenditionKey]] = [:]

    private var referencesByIdentifier: [UInt16: [RenditionKey]] = [:]

    private var linksByTarget: [RenditionKey: [RenditionKey]] = [:]


    // MARK: - Lifecycle

    init(_ renditions: some Sequence<Rendition>) {
        for rendition in renditions {
            keysByName[rendition.name, default: []].append(rendition.key)
            keysByKind[rendition.kind, default: []].append(rendition.key)
            keysByIdentifier[rendition.key[.identifier], default: []].append(rendition.key)

            if rendition.kind == .packedImage || rendition.kind == .internalLink {
                for target in rendition.references {
                    linksByTarget[target, default: []].append(rendition.key)
                }
                continue
            }

            for reference in rendition.references {
                if referrersByReference[reference] == nil {
                    referencesByIdentifier[reference[.identifier], default: []].append(reference)
                }

                referrersByReference[reference, default: []].append(rendition.key)
            }
        }
    }


    // MARK: - References

    func referrers(of key: RenditionKey) -> [RenditionKey] {
        var referrers = linksByTarget[key] ?? []
        for reference in referencesByIdentifier[key[.identifier]] ?? [] where key.matches(reference: reference) {
            for referrer in referrersByReference[reference] ?? [] where !referrers.contains(referrer) {
                referrers.append(referrer)
            }
        }

        return referrers
    }

}
