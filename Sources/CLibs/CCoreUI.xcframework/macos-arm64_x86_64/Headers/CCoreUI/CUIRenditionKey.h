#import <Foundation/Foundation.h>

#import "CoreUITypes.h"

struct _renditionkeyfmt;

NS_ASSUME_NONNULL_BEGIN

@interface CUIRenditionKey : NSObject <NSCopying, NSCoding>

+ (instancetype)renditionKey;
+ (instancetype)renditionKeyWithKeyList:(const struct _renditionkeytoken *)keyList;

- (instancetype)initWithKeyList:(const struct _renditionkeytoken *)keyList;
- (instancetype)initWithThemeElement:(long long)element
                           themePart:(long long)part
                           themeSize:(long long)size
                      themeDirection:(long long)direction
                          themeValue:(long long)value
                     themeDimension1:(long long)dimension1
                     themeDimension2:(long long)dimension2
                          themeState:(long long)state
              themePresentationState:(long long)presentationState
                          themeLayer:(long long)layer
                          themeScale:(long long)scale
                     themeIdentifier:(long long)identifier;

@property (nonatomic) long long themeElement;
@property (nonatomic) long long themePart;
@property (nonatomic) long long themeSize;
@property (nonatomic) long long themeDirection;
@property (nonatomic) long long themeValue;
@property (nonatomic) long long themePreviousValue;
@property (nonatomic) long long themeDimension1;
@property (nonatomic) long long themeDimension2;
@property (nonatomic) long long themeState;
@property (nonatomic) long long themePreviousState;
@property (nonatomic) long long themePresentationState;
@property (nonatomic) long long themeLayer;
@property (nonatomic) long long themeScale;
@property (nonatomic) long long themeIdiom;
@property (nonatomic) long long themeSubtype;
@property (nonatomic) long long themeSizeClassHorizontal;
@property (nonatomic) long long themeSizeClassVertical;
@property (nonatomic) long long themeMemoryClass;
@property (nonatomic) long long themeGraphicsClass;
@property (nonatomic) long long themeIdentifier;
@property (nonatomic) long long themeAppearance;
@property (nonatomic) long long themeLocalization;
@property (nonatomic) long long themeDisplayGamut;
@property (nonatomic) long long themeDeploymentTarget;
@property (nonatomic) long long themeGlyphSize;
@property (nonatomic) long long themeGlyphWeight;

- (const struct _renditionkeytoken *)keyList;
- (void)setValuesFromKeyList:(const struct _renditionkeytoken *)keyList;
- (void)copyValuesFromKeyList:(const struct _renditionkeytoken *)keyList;
- (void)removeValueForKeyTokenIdentifier:(long long)identifier;

- (NSString *)nameOfAttributeName:(int)attribute;
- (NSString *)descriptionBasedOnKeyFormat:(const struct _renditionkeyfmt *)keyFormat;

@end

NS_ASSUME_NONNULL_END
