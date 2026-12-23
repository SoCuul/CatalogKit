#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CoreUITypes.h"

struct _BOMStorage;
struct _carextendedMetadata;
struct _carheader;
struct _renditionkeyfmt;
struct FontValue;

NS_ASSUME_NONNULL_BEGIN

@interface CUICommonAssetStorage : NSObject

+ (BOOL)isValidAssetStorageWithURL:(NSURL *)url;
+ (BOOL)isValidAssetStorageWithBytes:(const void *)bytes length:(unsigned long long)length;

- (nullable instancetype)initWithPath:(NSString *)path;
- (nullable instancetype)initWithPath:(NSString *)path forWriting:(BOOL)forWriting;
- (nullable instancetype)initWithBytes:(const void *)bytes length:(unsigned long long)length;

- (nullable NSString *)path;
- (BOOL)swapped;

#pragma mark - Header

@property (nonatomic) struct _carheader *header;
@property (nonatomic) struct _carextendedMetadata *extendedMetadata;

- (unsigned int)storageVersion;
- (unsigned int)schemaVersion;
- (unsigned int)coreuiVersion __attribute__((availability(macos, obsoleted=14.0)));
- (unsigned int)distilledInCoreUIVersion API_AVAILABLE(macos(14.0));
- (nullable const char *)versionString;
- (nullable const char *)mainVersionString;
- (long long)storageTimestamp;
- (unsigned int)renditionCount;
- (unsigned int)colorSpaceID;
- (int)keySemantics;
- (nullable id)uuid;
- (unsigned int)associatedChecksum;

- (NSString *)authoringTool;
- (NSString *)deploymentPlatformVersion;
/// `deploymentPlatformString` as a platform code, -1 when unrecognized
- (long long)deploymentPlatform;
- (NSString *)deploymentPlatformString API_AVAILABLE(macos(13.0));
- (nullable id)thinningArguments;
- (unsigned int)thinnedWithCoreUIVersion API_AVAILABLE(macos(13.0));

@property (nonatomic, strong) NSData *globals;
- (nullable id)catalogGlobalData;

#pragma mark - Keys

@property (nonatomic) struct _renditionkeyfmt *keyfmt;

- (const struct _renditionkeyfmt *)keyFormat;
- (nullable id)keyFormatData;
- (BOOL)usesCUISystemThemeRenditionKey;
- (long long)maximumRenditionKeyTokenCount;

- (id)allRenditionNames;
- (id)renditionNamesWithKeys;
- (nullable NSString *)renditionNameForKeyList:(struct _renditionkeytoken *)keyList;
- (nullable NSString *)renditionNameForKeyBaseList:(struct _renditionkeytoken *)keyList;
- (nullable const struct _renditionkeytoken *)renditionKeyForName:(const char *)name hotSpot:(CGPoint *)hotSpot;

#pragma mark - Records

- (nullable NSData *)assetForKey:(NSData *)key;
- (BOOL)assetExistsForKey:(NSData *)key;
- (BOOL)assetExistsForKeyData:(const void *)key length:(unsigned long long)length;
- (id)allAssetKeys;
- (id)assetKeysMatchingBlock:(id)matcher;

- (BOOL)enumerateKeysAndObjectsUsingBlock:(void (^)(struct _renditionkeytoken *_Nullable keyList, NSData *_Nullable csiData))block;
/// Includes records `-enumerateKeysAndObjectsUsingBlock:` skips
- (void)enumerateKeysAndObjectsWithoutIgnoringUsingBlock:(void (^)(struct _renditionkeytoken *_Nullable keyList, NSData *_Nullable csiData))block;

- (nullable id)renditionInfoForIdentifier:(unsigned short)identifier;

#pragma mark - Appearances and Localizations

@property (nonatomic, readonly) NSDictionary *appearances;
- (nullable NSString *)nameForAppearanceIdentifier:(unsigned short)identifier;
- (unsigned short)appearanceIdentifierForName:(NSString *)name;

- (id)localizations;
- (nullable NSString *)nameForLocalizationIdentifier:(unsigned short)identifier;
- (unsigned short)localizationIdentifierForName:(NSString *)name;

#pragma mark - Colors and Fonts

- (BOOL)hasColorForName:(const char *)name;
- (BOOL)getColor:(struct _colordef *)color forName:(const char *)name;
- (BOOL)enumerateColorsBlock:(void (^)(NSString *_Nullable name, unsigned char r, unsigned char g, unsigned char b, unsigned char a))block API_AVAILABLE(macos(14.0));

- (float)fontSizeForFontSizeType:(NSString *)fontSizeType;
- (BOOL)getFontName:(id _Nullable *_Nullable)fontName baselineOffset:(float *)baselineOffset forFontType:(NSString *)fontType;
- (BOOL)getBaselineOffset:(float *)baselineOffset forFontType:(NSString *)fontType;

#pragma mark - Tables

@property (nonatomic) void *imagedb;
@property (nonatomic, nullable) void *colordb;
@property (nonatomic) void *fontdb;
@property (nonatomic) void *fontsizedb;
@property (nonatomic) void *facetKeysdb;
@property (nonatomic) void *bitmapKeydb;
@property (nonatomic) void *appearancedb;
@property (nonatomic) void *localizationdb;

- (id)externalTags;
- (void)setExternalTags:(id)externalTags;

- (void)enumerateBitmapIndexUsingBlock:(id)block;
- (int)validateBitmapInfo;
- (int)validatekeyformat;

#pragma mark - Private

- (struct _BOMStorage *)_bomStorage;
- (BOOL)_commonInitWithStorage:(struct _BOMStorage *)storage forWritting:(BOOL)forWriting;
- (void)_initDefaultHeaderVersion:(double)version versionString:(const char *)versionString;
- (void)_bringHeaderInfoUpToDate;
- (void)_loadExtendedMetadata;
- (long long)_storagefileTimestamp;
- (id)_readAppearances;
- (const struct FontValue *)_fontValueForFontType:(NSString *)fontType;
- (BOOL)_buildBitmapInfoIntoDictionary:(NSMutableDictionary *)dictionary;
- (void)_addBitmapIndexForNameIdentifier:(unsigned short)identifier
                               attribute:(int)attribute
                               withValue:(unsigned short)value
                            toDictionary:(NSMutableDictionary *)dictionary;
- (struct _renditionkeytoken)_swapRenditionKeyToken:(struct _renditionkeytoken)token;
- (void)_swapRenditionKeyArray:(unsigned short *)keyArray;
- (void)_swapKeyFormat __attribute__((availability(macos, obsoleted=26.3)));
- (void)_swapHeader __attribute__((availability(macos, obsoleted=27.0)));

@end

NS_ASSUME_NONNULL_END
