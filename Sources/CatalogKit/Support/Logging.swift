import OSLog

enum CatalogLog {
    static let catalog = Logger(subsystem: "com.socuul.CatalogKit", category: "catalog")

    static let decode = Logger(subsystem: "com.socuul.CatalogKit", category: "decode")

    static let encode = Logger(subsystem: "com.socuul.CatalogKit", category: "encode")
}


enum CatalogSignpost {
    static let catalog = OSSignposter(logger: CatalogLog.catalog)
    static let decode = OSSignposter(logger: CatalogLog.decode)
    static let encode = OSSignposter(logger: CatalogLog.encode)
}
