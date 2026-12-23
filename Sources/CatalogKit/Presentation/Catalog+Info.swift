import Foundation

extension Catalog {

    /// A titled group of facts about a catalog, such as how it was built or which appearances it names.
    public struct InfoSection: Hashable, Sendable {

        /// One fact about a catalog, such as `Platform` and `macOS`.
        public struct Row: Hashable, Sendable {
            /// What the fact is about, such as `Platform`.
            public let title: String

            /// The fact itself, such as `macOS`.
            public let value: String
        }


        // MARK: -

        /// The section's heading, such as `Authoring`.
        public let title: String

        /// The section's facts, in the order they're shown.
        public let rows: [Row]

        init(title: String, rows: [(title: String, value: String)]) {
            self.title = title
            self.rows = rows.map { Row(title: $0.title, value: $0.value) }
        }

    }

    /// Lists how the catalog was built and what it holds, as titled sections of rows.
    ///
    /// A section with nothing to say is left out, such as Platform for a catalog with no metadata.
    /// A ProKit catalog adds its App Bezels and App Glyphs tables at the end.
    ///
    /// - Parameter locale: How dates, counts and language names are written.
    ///   `en_US_POSIX` gives a count without grouping, as in `54119`.
    public func infoSections(locale: Locale = .current) -> [InfoSection] {
        let sections = [
            authoringSection(),
            versionsSection(),
            platformSection(),
            dateSection(locale: locale),
            contentsSection(locale: locale),
            buildSection(),
            drawingSection(),
            appearancesSection(),
            localizationsSection(locale: locale),
        ]

        return sections.compactMap { $0 } + proKitSections()
    }

}


// MARK: - Sections

private extension Catalog {

    func authoringSection() -> InfoSection {
        var rows: [(title: String, value: String)] = [
            ("Built With", header.version.nilIfEmpty ?? "Unknown"),
        ]
        if let tool = metadata?.authoringTool.nilIfEmpty {
            rows.append(("Tool", tool))
        }
        rows.append(("Main Version", header.mainVersion.nilIfEmpty ?? "Unknown"))
        rows.append(("Origin", origin.description))

        // A ProKit header ends before the key semantics field
        if !header.isProKit {
            rows.append(("Key Semantics", keySemanticsDescription(header.keySemantics)))
            rows.append(("Color Space", colorSpaceDescription()))
        }

        return InfoSection(title: "Authoring", rows: rows)
    }

    func keySemanticsDescription(_ keySemantics: CatalogHeader.KeySemantics?) -> String {
        guard let keySemantics else { return "Unknown" }

        // An unknown value's description already carries its number
        if case .unknown = keySemantics {
            return keySemantics.description
        }

        return "\(keySemantics) (\(keySemantics.rawValue))"
    }

    func colorSpaceDescription() -> String {
        guard let colorSpace = header.colorSpace, let id = header.colorSpaceID else { return "Unknown" }

        return "\(colorSpace) (\(id))"
    }

    func versionsSection() -> InfoSection {
        let storageVersion = String(header.storageVersion)

        guard header.isProKit else {
            return InfoSection(title: "Versions", rows: [
                ("CoreUI Version", String(header.frameworkVersion)),
                ("Schema Version", header.schemaVersion.map(String.init) ?? "Unknown"),
                ("Storage Version", storageVersion),
            ])
        }

        return InfoSection(title: "Versions", rows: [
            ("ProKit Build", String(header.frameworkVersion)),
            ("Valid Look", header.validLook?.description ?? "Unknown (\(header.schemaVersion ?? 0))"),
            ("Byte Order", header.isBigEndian ? "Big-Endian" : "Little-Endian"),
            ("Storage Version", storageVersion),
        ])
    }

    func platformSection() -> InfoSection? {
        let platform = metadata?.platformName
        let version = metadata?.deploymentPlatformVersion.nilIfEmpty

        guard platform != nil || version != nil else { return nil }

        return InfoSection(title: "Platform", rows: [
            ("Platform", platform ?? "Unknown"),
            ("Platform Version", version ?? "Unknown"),
        ])
    }

    func dateSection(locale: Locale) -> InfoSection? {
        guard let timestamp = header.timestamp else { return nil }

        // Not `Date.formatted`, whose abbreviated style spells German and Japanese dates differently and drops a Saudi locale's calendar
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateStyle = .medium
        formatter.timeStyle = .short

        return InfoSection(title: "Date", rows: [
            ("Modified", formatter.string(from: timestamp)),
            ("UNIX Timestamp", String(Int(timestamp.timeIntervalSince1970))),
        ])
    }

    func contentsSection(locale: Locale) -> InfoSection {
        InfoSection(title: "Contents", rows: [
            ("Renditions", header.renditionCount.formatted(.number.locale(locale))),
        ])
    }

    func buildSection() -> InfoSection? {
        var rows: [(title: String, value: String)] = []

        // Zero is unset for both
        if let uuid = header.uuid, uuid != UUID(uuid: UUID_NULL) {
            rows.append(("Build UUID", uuid.uuidString))
        }
        if let checksum = header.associatedChecksum, checksum != 0 {
            rows.append(("Associated Checksum", String(format: "%08X", checksum)))
        }
        if let thinning = metadata?.thinningArguments.nilIfEmpty {
            rows.append(("Thinning Arguments", thinning))
        }

        // In stored order: a rendition can only vary by an attribute its catalog's keys have a slot for
        let keyAttributes = keyFormat.attributes.map(\.title)
        if !keyAttributes.isEmpty {
            rows.append(("Key Format", keyAttributes.joined(separator: ", ")))
        }

        return rows.isEmpty ? nil : InfoSection(title: "Build", rows: rows)
    }

    func drawingSection() -> InfoSection? {
        // Left out of a catalog with no globals, rather than shown as six "No" rows
        guard let globals else { return nil }

        return InfoSection(title: "Drawing", rows: [
            ("Custom Tint Colors", globals.allowsCustomTintColors.yesNo),
            ("System Tint Colors", globals.allowsSystemTintColors.yesNo),
            ("Vibrancy", globals.allowsVibrancy.yesNo),
            ("Brightness Adjustments", globals.supportsBrightnessAdjustments.yesNo),
            ("White Point Adjustments", globals.supportsWhitePointAdjustments.yesNo),
            ("Multiple Appearances for Effects", globals.supportsMultipleAppearancesForEffects.yesNo),
            ("Default Blend Mode", globals.defaultBlendMode.description),
        ])
    }

    func appearancesSection() -> InfoSection {
        let rows = appearances
            .sorted { $0.identifier < $1.identifier }
            .map { (title: $0.name, value: String($0.identifier)) }

        // A catalog with no appearance table still has the system one
        return InfoSection(title: "Appearances", rows: rows.isEmpty ? [("NSAppearanceNameSystem", "0")] : rows)
    }

    func localizationsSection(locale: Locale) -> InfoSection? {
        guard !localizations.isEmpty else { return nil }

        let rows = localizations
            .map { (title: locale.languageName($0.name), value: String($0.identifier)) }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }

        return InfoSection(title: "Localizations", rows: rows)
    }

    func proKitSections() -> [InfoSection] {
        guard let names = proKitNames else { return [] }

        var sections: [InfoSection] = []

        if !names.zeroCodeBezels.isEmpty {
            let rows = zeroCodeRows(names.zeroCodeBezels, in: names, kind: "Bezel")
            sections.append(InfoSection(title: "App Bezels", rows: rows))
        }
        if !names.zeroCodeGlyphs.isEmpty {
            let rows = zeroCodeRows(names.zeroCodeGlyphs, in: names, kind: "Glyph")
            sections.append(InfoSection(title: "App Glyphs", rows: rows))
        }

        return sections
    }

    // Each number to the element and part it draws, by name where the catalog names them
    func zeroCodeRows(
        _ table: [UInt16: ProKitNames.ZeroCodeEntry],
        in names: ProKitNames,
        kind: String
    ) -> [(title: String, value: String)] {
        var rows: [(title: String, value: String)] = []

        for (number, entry) in table.sorted(by: { $0.key < $1.key }) {
            let element = names.elements[entry.element]?.display ?? String(entry.element)
            let part = names.parts[entry.part]?.display ?? String(entry.part)
            rows.append((title: "\(kind) \(number)", value: "\(element): \(part)"))
        }

        return rows
    }

}
