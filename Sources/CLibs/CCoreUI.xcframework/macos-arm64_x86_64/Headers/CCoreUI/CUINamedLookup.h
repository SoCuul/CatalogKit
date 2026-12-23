#import <Foundation/Foundation.h>

@class CUIRenditionKey, CUIThemeRendition;

NS_ASSUME_NONNULL_BEGIN

@interface CUINamedLookup : NSObject <NSLocking>

/// `theme` is the store's `themeIndex`
- (nullable instancetype)initWithName:(nullable NSString *)name
                    usingRenditionKey:(CUIRenditionKey *)key
                            fromTheme:(unsigned long long)theme;

@property (nonatomic, copy, nullable) NSString *name;
@property (nonatomic, copy) CUIRenditionKey *key;
@property (nonatomic) unsigned long long storageRef;

@property (nonatomic, readonly) CUIRenditionKey *renditionKey;
@property (nonatomic, readonly, nullable) NSString *renditionName;
/// Only on lookups made from a signed key
@property (nonatomic, readonly, nullable) NSString *keySignature;

@property (nonatomic, readonly) long long idiom;
@property (nonatomic, readonly) unsigned long long subtype;
@property (nonatomic, readonly) long long sizeClassHorizontal;
@property (nonatomic, readonly) long long sizeClassVertical;
@property (nonatomic, readonly) long long memoryClass;
@property (nonatomic, readonly) long long graphicsClass;
@property (nonatomic, readonly) long long displayGamut;
@property (nonatomic, readonly) long long layoutDirection;
@property (nonatomic, readonly) long long appearanceIdentifier;
@property (nonatomic, readonly, nullable) NSString *appearance;
@property (nonatomic, readonly) BOOL representsOnDemandContent;

- (BOOL)isTintable;

@property (nonatomic, readonly, nullable) CUIThemeRendition *_rendition;
@property (nonatomic, readonly) unsigned int _distilledInVersion;
@property (nonatomic, readonly) BOOL _cacheRenditionProperties;

- (nullable CUIThemeRendition *)_renditionForSpecificKey:(CUIRenditionKey *)key;

@end

NS_ASSUME_NONNULL_END
