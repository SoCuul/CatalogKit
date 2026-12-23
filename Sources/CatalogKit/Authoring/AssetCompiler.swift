import Foundation

/// Compiles authored assets into a catalog the way Xcode does, by running `actool`.
///
/// Needs Xcode installed.
public enum AssetCompiler {

    /// Compiles an Icon Composer `.icon` bundle as an icon named `name`.
    ///
    /// The icon is built for the platform and deployment target `metadata` records, so its renditions match the catalog's own icon.
    ///
    /// - Returns: The catalog `actool` built.
    ///
    /// - Throws: ``AuthoringError/compilerUnavailable`` without Xcode,
    ///   ``AuthoringError/unknownPlatform`` when `metadata` names no platform `actool` builds for,
    ///   and ``AuthoringError/compilationFailed(_:)`` with `actool`'s reasons when it refuses the bundle.
    public static func compileComposedIcon(
        _ bundle: URL,
        as name: String,
        matching metadata: CatalogMetadata?
    ) async throws(AuthoringError) -> Catalog {
        try await compile(matching: metadata) { directory in
            // actool names every rendition after the bundle's file name, not the --app-icon value
            let icon = directory.appendingPathComponent(name).appendingPathExtension("icon")
            try FileManager.default.copyItem(at: bundle, to: icon)

            return ["--app-icon", name, icon.path]
        }
    }

    /// Compiles an SF Symbols template as a symbol named `name`, the way Xcode builds a `.symbolset`.
    ///
    /// The symbol is built for the platform and deployment target `metadata` records.
    ///
    /// - Returns: The catalog `actool` built.
    ///
    /// - Throws: ``AuthoringError/compilerUnavailable`` without Xcode,
    ///   ``AuthoringError/unknownPlatform`` when `metadata` names no platform `actool` builds for,
    ///   and ``AuthoringError/compilationFailed(_:)`` with `actool`'s reasons when the template doesn't validate.
    public static func compileSymbol(
        _ template: URL,
        as name: String,
        matching metadata: CatalogMetadata?
    ) async throws(AuthoringError) -> Catalog {
        try await compile(matching: metadata) { directory in
            // The symbol takes its name from the folder, not from the file inside it
            let assets = directory.appendingPathComponent("Assets.xcassets")
            let symbolSet = assets.appendingPathComponent(name).appendingPathExtension("symbolset")
            try FileManager.default.createDirectory(at: symbolSet, withIntermediateDirectories: true)
            try FileManager.default.copyItem(at: template, to: symbolSet.appendingPathComponent(template.lastPathComponent))

            let contents: [String: Any] = [
                "info": ["author": "xcode", "version": 1],
                "symbols": [["filename": template.lastPathComponent, "idiom": "universal"]],
            ]
            try JSONSerialization.data(withJSONObject: contents)
                .write(to: symbolSet.appendingPathComponent("Contents.json"))

            return [assets.path]
        }
    }

    private static func compile(
        matching metadata: CatalogMetadata?,
        _ prepare: (URL) throws -> [String]
    ) async throws(AuthoringError) -> Catalog {
        guard await run(["--find", "actool"]).status == 0 else { throw .compilerUnavailable }
        guard let platform = metadata?.platform else { throw .unknownPlatform }

        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let inputs: [String]
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            inputs = try prepare(directory)
        }
        catch {
            throw .compilationFailed(error.localizedDescription)
        }

        var arguments = [
            "actool",
            "--output-partial-info-plist", directory.appendingPathComponent("Info.plist").path,
            "--compile", directory.path,
        ]
        arguments += platformArguments(for: platform)
        if let version = metadata?.deploymentPlatformVersion, !version.isEmpty {
            arguments += ["--minimum-deployment-target", version]
        }
        arguments += inputs

        let (status, output) = await run(arguments)
        guard status == 0 else { throw .compilationFailed(reasons(in: output)) }

        do {
            let catalog = try Catalog(url: directory.appendingPathComponent("Assets.car"))

            // Both open on first use, which would be after the file is gone
            _ = catalog.reader
            _ = catalog.coreUI

            return catalog
        }
        catch {
            throw .compilationFailed("actool built a catalog that can't be read.")
        }
    }

    private static func platformArguments(for platform: DeploymentPlatform) -> [String] {
        switch platform {
            case .macOS: ["--platform", "macosx"]
            case .macCatalyst: ["--platform", "macosx", "--ui-framework-family", "uikit"]
            case .iOS: ["--platform", "iphoneos"]
            case .tvOS: ["--platform", "appletvos"]
            case .watchOS: ["--platform", "watchos"]
            case .visionOS: ["--platform", "xros"]
        }
    }

    private static func run(_ arguments: [String]) async -> (status: Int32, output: Data) {
        await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let process = Process()
                process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
                process.arguments = arguments

                let pipe = Pipe()
                process.standardOutput = pipe
                process.standardError = FileHandle.nullDevice

                do {
                    try process.run()
                }
                catch {
                    continuation.resume(returning: (-1, Data()))
                    return
                }

                // Read before waiting, or a full pipe stalls the process it's waiting on
                let output = pipe.fileHandleForReading.readDataToEndOfFile()
                process.waitUntilExit()
                continuation.resume(returning: (process.terminationStatus, output))
            }
        }
    }

    private static func reasons(in output: Data) -> String {
        // actool prints its result to stdout as a property list
        let plist = try? PropertyListSerialization.propertyList(from: output, format: nil) as? [String: Any]
        let errors = plist?["com.apple.actool.errors"] as? [[String: Any]] ?? []

        var descriptions: [String] = []
        for error in errors {
            guard let description = error["description"] as? String else { continue }

            descriptions.append(description)
        }

        return descriptions.isEmpty ? "actool exited without providing a reason." : descriptions.joined(separator: " ")
    }

}
