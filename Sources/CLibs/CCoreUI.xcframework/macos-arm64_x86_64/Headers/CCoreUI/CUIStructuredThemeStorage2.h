#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CoreUITypes.h"

@class CUICommonAssetStorage, CUINamedImageDescription;

NS_ASSUME_NONNULL_BEGIN

@protocol CUIStructuredThemeStorage2

- (NSDictionary *)localizations;
- (unsigned short)localizationIdentifierForName:(NSString *)name;

- (NSDictionary *)appearances;
- (unsigned short)appearanceIdentifierForName:(NSString *)name;
- (nullable NSString *)nameForAppearanceIdentifier:(unsigned short)identifier;

- (NSArray *)allImageNames;
- (nullable NSArray *)imagesWithName:(NSString *)name;
- (nullable const struct _renditionkeytoken *)renditionKeyForName:(NSString *)name;
- (BOOL)canGetRenditionWithKey:(const struct _renditionkeytoken *)key;

@optional
- (nullable id)renditionInfoForIdentifier:(unsigned short)identifier;
- (nullable CUICommonAssetStorage *)themeStore;
- (nullable NSString *)renditionNameForKeyList:(struct _renditionkeytoken *)keyList;
- (void)insertCGImage:(CGImageRef)image withName:(NSString *)name andDescription:(CUINamedImageDescription *)description;
- (void)removeImageNamed:(NSString *)name withDescription:(CUINamedImageDescription *)description;

@end

NS_ASSUME_NONNULL_END
