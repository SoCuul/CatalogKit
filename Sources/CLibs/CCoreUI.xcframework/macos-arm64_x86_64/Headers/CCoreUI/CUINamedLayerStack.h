#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUINamedLookup.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUINamedLayerStack : CUINamedLookup

+ (nullable CGImageRef)createRadiosityImageWithImage:(CGImageRef)image displayScale:(long long)displayScale CF_RETURNS_RETAINED;
+ (void)radiosityImageWithImage:(CGImageRef)image displayScale:(long long)displayScale completionHandler:(id)completionHandler;

- (nullable instancetype)initWithName:(nullable NSString *)name
                    usingRenditionKey:(CUIRenditionKey *)key
                            fromTheme:(unsigned long long)theme
                   resolvingWithBlock:(CUIRenditionKey *_Nullable (^)(CUIRenditionKey *baseKey))resolver;

@property (nonatomic, strong, nullable) NSArray *layers;
@property (nonatomic, readonly) CGSize size;
// Each from its own rendition. Nil when unresolved.
@property (nonatomic, readonly, nullable) CGImageRef flattenedImage;
@property (nonatomic, readonly, nullable) CGImageRef radiosityImage;

- (nullable id)layerImageAtIndex:(unsigned long long)index;

@end

NS_ASSUME_NONNULL_END
