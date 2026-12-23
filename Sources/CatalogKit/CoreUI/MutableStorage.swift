import CCoreUI
import Foundation

final class MutableStorage {

    private let storage: CUIMutableCommonAssetStorage

    var hasValidBitmapIndex: Bool { storage.validateBitmapInfo() != 0 }


    // MARK: - Lifecycle

    init?(url: URL) {
        // The initializer that takes no `forWriting:` empties `COLORS`
        guard CUICommonAssetStorage.isValidAssetStorage(with: url),
              let storage = CUIMutableCommonAssetStorage(path: url.path, forWriting: true)
                else { return nil }

        self.storage = storage
    }


    // MARK: - Header

    func setStorageVersion(_ version: UInt32) { storage.setStorageVersion(version) }
    func setSchemaVersion(_ version: UInt32) { storage.setSchemaVersion(version) }
    func setVersion(_ version: String) { storage.setVersionString(version) }
    func setRenditionCount(_ count: UInt32) { storage.setRenditionCount(count) }
    func setColorSpaceID(_ colorSpaceID: UInt32) { storage.setColorSpaceID(colorSpaceID) }
    func setKeySemantics(_ keySemantics: UInt32) { storage.setKeySemantics(Int32(bitPattern: keySemantics)) }
    func setUUID(_ uuid: UUID) { storage.setUuid(uuid as NSUUID) }
    func setAssociatedChecksum(_ checksum: UInt32) { storage.setAssociatedChecksum(checksum) }


    // MARK: - Extended metadata

    func setAuthoringTool(_ authoringTool: String) { storage.setAuthoringTool(authoringTool) }
    func setDeploymentPlatform(_ platform: String) { storage.setDeploymentPlatform(platform) }
    func setDeploymentPlatformVersion(_ version: String) { storage.setDeploymentPlatformVersion(version) }
    func setThinningArguments(_ arguments: String) { storage.setThinningArguments(arguments) }

    func setGlobals(_ archive: Data) { storage.setCatalogGlobalData(archive) }


    // MARK: - Tables

    func setIdentifier(_ identifier: UInt16, forAppearance name: String) {
        storage.setAppearanceIdentifier(identifier, forName: name)
    }

    func setIdentifier(_ identifier: UInt16, forLocalization name: String) {
        storage.setLocalizationIdentifier(identifier, forName: name)
    }

    func setThemeColor(_ color: BGRA, named name: String, excludeFromFilter: Bool = false) {
        let quad = _rgbquad(b: UInt32(color.blue), g: UInt32(color.green), r: UInt32(color.red), a: UInt32(color.alpha))
        storage.setColor(quad, forName: name, excludeFromFilter: excludeFromFilter)
    }

    func setThemeFont(named postScriptName: String, baselineOffset: Float, forSelector selector: String) {
        storage.setFontName(postScriptName, baselineOffset: baselineOffset, forFontSelector: selector)
    }

    func setThemeFontSize(_ pointSize: Float, forSelector selector: String) {
        storage.setFontSize(pointSize, forFontSizeSelector: selector)
    }


    // MARK: - Records

    func record(forKey key: KeyTokens) -> Data? {
        storage.asset(forKey: key.bytes(byteOrder: .little))
    }

    func setRecord(_ record: Data, forKey key: KeyTokens) -> Bool {
        storage.setAsset(record, forKey: key.bytes(byteOrder: .little))
    }

    func removeRecord(forKey key: KeyTokens) {
        storage.removeAsset(forKey: key.bytes(byteOrder: .little))
    }


    // MARK: - Assets

    func facet(named name: String) -> (key: [KeyToken], hotSpot: CGPoint)? {
        var hotSpot = CGPoint.zero
        guard let keyList = name.withCString({ storage.renditionKey(forName: $0, hotSpot: &hotSpot) }) else {
            return nil
        }

        return ([KeyToken](keyList: keyList), hotSpot)
    }

    func setFacet(named name: String, key: [KeyToken], hotSpot: CGPoint = .zero) {
        key.withKeyList { keyList in
            name.withCString { storage.setRenditionKey(keyList, hotSpot: hotSpot, forName: $0) }
        }
    }

    func removeFacet(named name: String) -> Bool {
        storage.removeAssetName(name)
    }


    // MARK: - Bitmap index

    func rebuildBitmapIndex() {
        // Without the flag CoreUI refills its own copy of the index and never writes the tree
        storage.useBitmapIndex = true
        storage.updateBitmapInfo()
    }


    // MARK: - Saving

    func compact() -> Bool {
        storage.write(toDiskAndCompact: true)
    }

}
