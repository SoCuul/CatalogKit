#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CoreUITypes.h"
#import "CUIStructuredThemeStorage.h"
#import "CUIStructuredThemeStorage2.h"

@class CUICommonAssetStorage;

struct _renditionkeyfmt;

NS_ASSUME_NONNULL_BEGIN

@interface CUIStructuredThemeStore : NSObject <CUIStructuredThemeStorage, CUIStructuredThemeStorage2>

- (nullable instancetype)initWithURL:(NSURL *)url;
- (nullable instancetype)initWithPath:(NSString *)path;
- (nullable instancetype)initWithBytes:(const void *)bytes length:(unsigned long long)length;

@property (nonatomic) unsigned long long themeIndex;

- (CUICommonAssetStorage *)themeStore;
- (CUICommonAssetStorage *)store;
- (nullable NSString *)bundleID;

- (unsigned long long)colorSpaceID;
- (NSString *)defaultAppearanceName;

#pragma mark - Keys

- (const struct _renditionkeyfmt *)keyFormat;
- (const struct _renditionkeyfmt *)renditionKeyFormat;
- (BOOL)usesCUISystemThemeRenditionKey;
- (long long)maximumRenditionKeyTokenCount;

- (nullable NSData *)convertRenditionKeyToKeyData:(const struct _renditionkeytoken *)key;
- (nullable const struct _renditionkeytoken *)renditionKeyForName:(NSString *)name cursorHotSpot:(CGPoint *)hotSpot;
- (nullable NSString *)renditionNameForKeyList:(struct _renditionkeytoken *)keyList;
- (nullable NSString *)debugDescriptionForKeyList:(const struct _renditionkeytoken *)keyList;

- (nullable NSString *)keySignatureForKey:(const struct _renditionkeytoken *)key;
- (nullable NSString *)baseGradationKeySignatureForKey:(const struct _renditionkeytoken *)key;
- (nullable NSString *)copyLookupKeySignatureForKey:(const struct _renditionkeytoken *)key;
- (nullable NSString *)copyKeySignatureForKey:(const struct _renditionkeytoken *)key
                              withBytesNoCopy:(char *)bytes
                                       length:(unsigned long long)length;

#pragma mark - Renditions

- (BOOL)assetExistsForKey:(struct _renditionkeytoken *)key;
- (nullable id)lookupAssetForKey:(struct _renditionkeytoken *)key;
- (nullable id)renditionInfoForIdentifier:(unsigned short)identifier;
- (void)clearRenditionCache;

#pragma mark - Private

- (void)_commonInit;
- (nullable NSData *)_newRenditionKeyDataFromKey:(struct _renditionkeytoken *)key;
- (BOOL)_formatStorageKeyArrayBytes:(void *)bytes length:(unsigned long long)length fromKey:(struct _renditionkeytoken *)key;
- (void)_updateKeyWithCompatibilityMapping:(struct _renditionkeytoken *)key;

@end

NS_ASSUME_NONNULL_END
