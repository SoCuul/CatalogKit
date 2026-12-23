#import <Foundation/Foundation.h>

#import "CoreUITypes.h"

@class CUIThemeRendition;

NS_ASSUME_NONNULL_BEGIN

@protocol CUIStructuredThemeStorage <NSObject>

- (NSDictionary *)catalogGlobals;
- (unsigned int)authoredWithSchemaVersion;
- (unsigned int)distilledInCoreUIVersion;
- (unsigned int)documentFormatVersion;

- (BOOL)canGetRenditionWithKey:(const struct _renditionkeytoken *)key;
- (nullable CUIThemeRendition *)renditionWithKey:(const struct _renditionkeytoken *)key;
- (nullable CUIThemeRendition *)renditionWithKey:(const struct _renditionkeytoken *)key
                               usingKeySignature:(nullable NSString *)keySignature;

- (double)fontSizeForFontSizeType:(NSString *)fontSizeType;
- (BOOL)getFontName:(id _Nullable *_Nullable)fontName
     baselineOffset:(double *)baselineOffset
        forFontType:(NSString *)fontType;

- (BOOL)hasPhysicalColorWithName:(NSString *)name;
- (BOOL)getPhysicalColor:(struct _colordef *)color withName:(NSString *)name;

@optional
- (unsigned long long)colorSpaceID;

@end

NS_ASSUME_NONNULL_END
