#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CoreUITypes.h"
#import "CUICommonAssetStorage.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUIMutableCommonAssetStorage : CUICommonAssetStorage

- (nullable instancetype)initWithPath:(NSString *)path;

- (BOOL)writeToDisk;
- (BOOL)writeToDiskAndCompact:(BOOL)compact;

#pragma mark - Header

- (void)setStorageVersion:(unsigned int)version;
- (void)setSchemaVersion:(unsigned int)version;
- (void)setVersionString:(const char *)versionString;
- (void)setRenditionCount:(unsigned int)count;
- (void)setColorSpaceID:(unsigned int)colorSpaceID;
- (void)setKeySemantics:(int)keySemantics;
- (void)setUuid:(id)uuid;
- (void)setAssociatedChecksum:(unsigned int)checksum;

- (void)setAuthoringTool:(id)authoringTool;
- (void)setDeploymentPlatform:(id)platform;
- (void)setDeploymentPlatformVersion:(id)version;
- (void)setThinningArguments:(id)arguments;
- (void)setCatalogGlobalData:(id)data;

#pragma mark - Keys

- (void)setKeyFormatData:(id)data;
- (void)setEnableLargeCarKeyWorkaround:(BOOL)enabled;

- (void)setRenditionKey:(const struct _renditionkeytoken *)key hotSpot:(CGPoint)hotSpot forName:(const char *)name;
- (BOOL)removeAssetName:(NSString *)name;
- (BOOL)removeAssetNameKey:(const void *)key withLength:(unsigned long long)length;
/// Drops unreferenced facet entries, returns whether any went
- (BOOL)_removedUnusedNames API_AVAILABLE(macos(26.0));

#pragma mark - Records

- (BOOL)setAsset:(NSData *)asset forKey:(NSData *)key;
- (BOOL)setAsset:(NSData *)asset forKey:(const void *)key withLength:(unsigned long long)length;
- (void)removeAssetForKey:(NSData *)key;
- (void)removeAssetForKey:(const void *)key withLength:(unsigned long long)length;

#pragma mark - Tables

- (void)setAppearanceIdentifier:(unsigned short)identifier forName:(NSString *)name;
- (void)setLocalizationIdentifier:(unsigned short)identifier forName:(NSString *)name;
- (void)setColor:(struct _rgbquad)color forName:(const char *)name excludeFromFilter:(BOOL)excludeFromFilter;
- (void)setFontName:(id)fontName baselineOffset:(float)baselineOffset forFontSelector:(id)fontSelector;
- (void)setFontSize:(float)fontSize forFontSizeSelector:(id)fontSizeSelector;

@property (nonatomic) BOOL useBitmapIndex;
- (BOOL)updateBitmapInfo;

#pragma mark - Private

- (void)_allocateExtendedMetadata;
- (BOOL)_saveBitmapInfo;
- (BOOL)_writeOutKeyFormatWithWorkaround;

@end

NS_ASSUME_NONNULL_END
