#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUINamedLookup.h"

@class CUICatalog;

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(26.0))
@interface CUINamedIconLayerStack : CUINamedLookup

- (nullable instancetype)initWithName:(nullable NSString *)name
                    usingRenditionKey:(CUIRenditionKey *)key
                            fromTheme:(unsigned long long)theme
                   resolvingWithBlock:(CUIRenditionKey *_Nullable (^)(CUIRenditionKey *baseKey, double scaleFactor))resolver;

/// Chiclet fill first (the background), then the groups
@property (nonatomic, strong, nullable) NSArray *layers;
@property (readonly) CGSize size;
@property (nonatomic, readonly, nullable) NSDictionary *renderingProperties;
@property (readonly) unsigned short sourceObjectVersion API_AVAILABLE(macos(27.0));

- (nullable instancetype)iconLayerStackByAppendingLayers:(NSArray *)layers;
- (nullable instancetype)iconLayerStackByAppendingLayerImages:(NSArray *)images;

- (nullable NSData *)dataRepresentationWithError:(NSError *_Nullable *_Nullable)error;

- (BOOL)_updateFromCatalog:(CUICatalog *)catalog
              displayGamut:(long long)displayGamut
               deviceIdiom:(long long)idiom
            appearanceName:(nullable NSString *)appearanceName;

@end

NS_ASSUME_NONNULL_END
